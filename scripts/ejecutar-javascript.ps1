[CmdletBinding(DefaultParameterSetName = 'Archivo')]
param(
    [Parameter(Mandatory = $true, ParameterSetName = 'Archivo')]
    [string[]]$Archivo,

    [Parameter(Mandatory = $true, ParameterSetName = 'Principal')]
    [switch]$Principal,

    [string]$IdPestana,

    [switch]$Modulo
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')
$Configuracion = Get-CdpConfiguration
$RaizProyecto = Split-Path -Parent $PSScriptRoot

if ($Principal) {
    if (!$Configuracion.ArchivoPrincipal) {
        throw 'Define archivoPrincipal en edge-cdp.json o usa -Archivo.'
    }
    $Archivo = Join-Path $RaizProyecto $Configuracion.ArchivoPrincipal
}

$Rutas = foreach ($Componente in $Archivo) {
    $ArchivoLocal = Get-Item -LiteralPath $Componente
    if ($ArchivoLocal -isnot [System.IO.FileInfo] -or $ArchivoLocal.Extension -notin '.js', '.mjs') {
        throw "Selecciona un archivo .js o .mjs: $Componente"
    }
    $ArchivoLocal.FullName
}

$EntradasModulo = foreach ($Entrada in $Configuracion.EntradasModulo) {
    [IO.Path]::GetFullPath((Join-Path $RaizProyecto $Entrada))
}

function Wait-EdgeDocument($Socket, [string]$FiltroPestana) {
    $ComprobarPagina = @'
(() => {
    return {
        url: location.href,
        documento: performance.timeOrigin,
        listo: document.readyState === 'complete'
    };
})()
'@
    $Limite = [Threading.CancellationTokenSource]::new(30000)
    $DocumentoListo = $null
    try {
        while (!$Limite.IsCancellationRequested) {
            try {
                $Pagina = (Invoke-JavaScript $Socket $ComprobarPagina $true $Limite.Token).value
                $Coincide = $Pagina.listo -and $Pagina.url -like $FiltroPestana
                if ($Coincide -and $DocumentoListo.url -eq $Pagina.url -and
                    $DocumentoListo.documento -eq $Pagina.documento) { return }
                $DocumentoListo = if ($Coincide) { $Pagina }
            } catch {
                if ($Limite.IsCancellationRequested) { break }
                if ($_.Exception.Message -notmatch 'Execution context was destroyed|Inspected target navigated|Cannot find default execution context') { throw }
                $DocumentoListo = $null
            }
            Start-Sleep -Milliseconds 300
        }
        throw "Edge no cargo un documento estable que coincida con $FiltroPestana en 30 segundos."
    } finally {
        $Limite.Dispose()
    }
}

function Invoke-Componente($Socket, $Ruta) {
    $EsModulo = $Modulo -or [IO.Path]::GetExtension($Ruta) -eq '.mjs' -or $Ruta -in $EntradasModulo
    $BindingSalida = $null
    if ($EsModulo) {
        $Esbuild = Join-Path $RaizProyecto '.tools/esbuild.exe'
        if (!(Test-Path -LiteralPath $Esbuild -PathType Leaf)) {
            throw "No se encontro el ejecutable de esbuild en $Esbuild."
        }
        $Origen = ([uri]::new("$Ruta.cdp-bundle.js")).AbsoluteUri
        $OrigenJS = $Origen.Replace("'", "\'")
        $RaizFuentes = ([uri]::new([uri]$Origen, '.')).AbsoluteUri
        $BindingSalida = '__cdp_salida_' + [guid]::NewGuid().ToString('N')
        $Inicio = @"
(async () => {
    'use strict';
    const clave = Symbol.for('$($Configuracion.ClaveEjecucion)');
    const avisarSalida = globalThis['$BindingSalida'];
    delete globalThis['$BindingSalida'];
    if (globalThis[clave]) throw new Error('Ya hay una ejecucion activa en esta pestana.');
    const temporizadores = new Set();
    let resolverCancelacion;
    const cancelacion = new Promise(resolve => { resolverCancelacion = resolve; });
    const detener = (pausado = false) => {
        for (const id of temporizadores) globalThis.clearTimeout(id);
        temporizadores.clear();
        resolverCancelacion('detenido');
        if (pausado) avisarSalida('detenido');
        return true;
    };
    const setTimeout = (callback, ms, ...args) => {
        const id = globalThis.setTimeout(() => {
            temporizadores.delete(id);
            callback(...args);
        }, ms);
        temporizadores.add(id);
        return id;
    };
    detener.origen = '$OrigenJS';
    globalThis[clave] = detener;
    try {
        return await Promise.race([cancelacion, (async () => {
"@
        $Fin = @'
            return 'terminado';
        })()]);
    } finally {
        detener();
        delete globalThis[clave];
    }
})();
'@
        $Importacion = ConvertTo-Json -InputObject ('./' + [IO.Path]::GetFileName($Ruta)) -Compress
        $OutputEncoding = [Text.UTF8Encoding]::new($false)
        Push-Location -LiteralPath ([IO.Path]::GetDirectoryName($Ruta))
        try {
            $Salida = "import $Importacion;" | & $Esbuild --bundle --platform=browser --format=esm `
                --sourcemap=inline "--source-root=$RaizFuentes" "--banner:js=$Inicio" "--footer:js=$Fin"
            if ($LASTEXITCODE -ne 0) {
                throw "No se pudo empaquetar $Ruta."
            }
            $Codigo = $Salida -join "`n"
        } finally {
            Pop-Location
        }
    } else {
        $Codigo = Get-Content -LiteralPath $Ruta -Raw -Encoding UTF8
        $Origen = ([uri]::new($Ruta)).AbsoluteUri
    }
    $Codigo += "`n//# sourceURL=$Origen"
    Write-Verbose "Origen CDP: $Origen"
    Write-Verbose "Enviando archivo a Edge: $Ruta"
    if ($BindingSalida) {
        [void](Invoke-CDP $Socket 'Runtime.addBinding' @{ name = $BindingSalida })
    }
    $Resultado = Invoke-JavaScript $Socket $Codigo $EsModulo -ModoREPL (!$EsModulo) -BindingSalida $BindingSalida
    if ($Resultado.value -eq 'detenido') {
        Write-Host 'Ejecucion detenida.'
    } elseif ($EsModulo -and $Resultado.value -ne 'terminado') {
        throw 'Edge no confirmo el final de la ejecucion.'
    } else {
        Write-Host "Ejecutado: $Ruta"
    }
}

if (!$IdPestana) {
    & (Join-Path $PSScriptRoot 'Start-DebugModeMicrosoftEdge.ps1')
}
$Destino = Get-EdgeTargetWebSocket $IdPestana $Configuracion.FiltroPestana
$Socket = [System.Net.WebSockets.ClientWebSocket]::new()
try {
    [void]$Socket.ConnectAsync($Destino, [Threading.CancellationToken]::None).GetAwaiter().GetResult()
    Wait-EdgeDocument $Socket $Configuracion.FiltroPestana
    foreach ($Ruta in $Rutas) {
        Invoke-Componente $Socket $Ruta
    }
} finally {
    $Socket.Dispose()
}
