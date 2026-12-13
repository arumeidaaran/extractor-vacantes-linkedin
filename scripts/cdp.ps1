$script:IdSolicitudCDP = 0

function Get-CdpConfiguration {
    $Proyecto = Split-Path -Parent $PSScriptRoot
    $RutaAjustes = Join-Path $Proyecto 'edge-cdp.json'
    $Ajustes = Get-Content -LiteralPath $RutaAjustes -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($Ajustes.filtroPestana -isnot [string] -or [string]::IsNullOrWhiteSpace($Ajustes.filtroPestana)) {
        throw "Define filtroPestana en $RutaAjustes."
    }

    if (!$Ajustes.urlInicial) {
        throw "Define urlInicial en $RutaAjustes."
    }
    if ($Ajustes.urlInicial -match '^(https?|file)://') {
        $UrlInicial = ([uri]$Ajustes.urlInicial).AbsoluteUri
    } else {
        $Pagina = Get-Item -LiteralPath (Join-Path $Proyecto $Ajustes.urlInicial)
        if ($Pagina -isnot [System.IO.FileInfo]) {
            throw "urlInicial debe ser una URL o un archivo local: $($Ajustes.urlInicial)."
        }
        $UrlInicial = ([uri]::new($Pagina.FullName)).AbsoluteUri
    }

    $Configuracion = @{
        UrlInicial = $UrlInicial
        FiltroPestana = $Ajustes.filtroPestana
        ArchivoPrincipal = $Ajustes.archivoPrincipal
        EntradasModulo = $Ajustes.entradasModulo
        ClaveEjecucion = $Ajustes.claveEjecucion
        NivelesConsola = $Ajustes.nivelesConsola
    }
    if ($Configuracion.UrlInicial -notlike $Configuracion.FiltroPestana) {
        throw "La URL inicial debe coincidir con filtroPestana en $RutaAjustes."
    }
    if ($Configuracion.ClaveEjecucion -notmatch '^[a-zA-Z0-9._-]+$') {
        throw 'claveEjecucion debe usar letras, numeros, puntos, guiones o guiones bajos.'
    }
    $Configuracion
}

function Assert-CdpConsoleLevels($Niveles) {
    if ($null -eq $Niveles) { return }
    if ($Niveles -isnot [array]) {
        throw 'nivelesConsola debe ser una lista en edge-cdp.json.'
    }
    foreach ($Nivel in $Niveles) {
        if ($Nivel -cnotin 'verbose', 'info', 'warning', 'error') {
            throw "Nivel de consola no valido: '$Nivel'. Usa verbose, info, warning o error."
        }
    }
}

function Get-EdgeTarget([string]$IdPestana, [string]$FiltroPestana) {
    $Destinos = Invoke-RestMethod -Uri 'http://127.0.0.1:9222/json/list' -TimeoutSec 5
    $Pestanas = @(
        $Destinos | Where-Object {
            $_.type -eq "page" -and
            $_.url -like $FiltroPestana -and
            (!$IdPestana -or $_.id -eq $IdPestana)
        }
    )

    if ($Pestanas.Count -ne 1) {
        if ($IdPestana) { throw "La pestana $IdPestana ya no esta disponible o no coincide con $FiltroPestana." }
        $Pestanas | Select-Object id, url | Format-Table | Out-Host
        throw "Se requiere una pestana que coincida con $FiltroPestana. Si hay varias, usa -IdPestana."
    }

    $Pestanas[0]
}

function Get-EdgeTargetWebSocket([string]$IdPestana, [string]$FiltroPestana) {
    [uri](Get-EdgeTarget $IdPestana $FiltroPestana).webSocketDebuggerUrl
}

function Invoke-JavaScript($Socket, $Codigo, [bool]$DevolverValor, $Cancelacion = [Threading.CancellationToken]::None, [bool]$ModoREPL = $true, [string]$BindingSalida, [scriptblock]$AlEvento) {
    $Respuesta = Invoke-CDP $Socket 'Runtime.evaluate' @{
        expression = $Codigo
        includeCommandLineAPI = $true
        awaitPromise = $true
        replMode = $ModoREPL
        returnByValue = $DevolverValor
    } $Cancelacion -BindingSalida $BindingSalida -AlEvento $AlEvento
    if ($Respuesta.exceptionDetails) {
        throw ($Respuesta.exceptionDetails | ConvertTo-Json -Depth 10)
    }
    $Respuesta.result
}

function Invoke-CDP($Socket, [string]$Metodo, [hashtable]$Parametros, $Cancelacion = [Threading.CancellationToken]::None, [scriptblock]$AlEvento, [string]$BindingSalida) {
    $script:IdSolicitudCDP++
    $IdSolicitud = $script:IdSolicitudCDP
    $Solicitud = @{ id = $IdSolicitud; method = $Metodo; params = $Parametros } | ConvertTo-Json -Depth 10 -Compress
    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Solicitud)

    Write-Verbose "CDP -> $Metodo"
    [void]$Socket.SendAsync(
        [System.ArraySegment[byte]]::new($Bytes),
        [System.Net.WebSockets.WebSocketMessageType]::Text,
        $true,
        $Cancelacion
    ).GetAwaiter().GetResult()

    $Buffer = [byte[]]::new(65536)

    do {
        $Memoria = [System.IO.MemoryStream]::new()

        try {
            do {
                $Mensaje = $Socket.ReceiveAsync(
                    [System.ArraySegment[byte]]::new($Buffer),
                    $Cancelacion
                ).GetAwaiter().GetResult()

                if ($Mensaje.MessageType -eq
                    [System.Net.WebSockets.WebSocketMessageType]::Close) {
                    throw [Net.WebSockets.WebSocketException]::new([Net.WebSockets.WebSocketError]::ConnectionClosedPrematurely)
                }

                $Memoria.Write($Buffer, 0, $Mensaje.Count)

            } until ($Mensaje.EndOfMessage)

            $Respuesta = [System.Text.Encoding]::UTF8.GetString(
                $Memoria.ToArray()
            ) | ConvertFrom-Json

        } finally {
            $Memoria.Dispose()
        }
        if ($AlEvento -and $Respuesta.method) {
            & $AlEvento $Respuesta
        }
        if ($BindingSalida -and $Respuesta.method -eq 'Runtime.bindingCalled' -and $Respuesta.params.name -eq $BindingSalida) {
            return @{ result = @{ value = $Respuesta.params.payload } }
        }

    } until ($Respuesta.id -eq $IdSolicitud)
    Write-Verbose "CDP <- $Metodo"

    if ($Respuesta.error) {
        throw $Respuesta.error.message
    }

    $Respuesta.result
}
