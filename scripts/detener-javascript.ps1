[CmdletBinding()]
param(
    [string]$IdPestana,

    # Usar solo cuando la pila de llamadas muestra el script que se quiere detener.
    [switch]$Pausado
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')

$EsperaCDP = [TimeSpan]::FromSeconds(15)

function Invoke-CdpStopOperation([string]$Operacion, [scriptblock]$Accion) {
    $Limite = [Threading.CancellationTokenSource]::new($EsperaCDP)
    try {
        & $Accion $Limite.Token
    } catch {
        if ($Limite.IsCancellationRequested) {
            throw "Edge no confirmo $Operacion al detener la ejecucion en $($EsperaCDP.TotalSeconds) segundos."
        }
        throw
    } finally {
        $Limite.Dispose()
    }
}

$Configuracion = Get-CdpConfiguration
$Destino = Get-EdgeTargetWebSocket $IdPestana $Configuracion.FiltroPestana
$Socket = [System.Net.WebSockets.ClientWebSocket]::new()
try {
    Invoke-CdpStopOperation 'la conexion WebSocket' {
        param($Token)
        [void]$Socket.ConnectAsync($Destino, $Token).GetAwaiter().GetResult()
    }
    $Estado = @{ Pausa = $null; Fuentes = @{} }
    Invoke-CdpStopOperation 'Debugger.enable' {
        param($Token)
        [void](Invoke-CDP $Socket 'Debugger.enable' @{} $Token -AlEvento {
            param($Evento)
            switch ($Evento.method) {
                'Debugger.scriptParsed' { $Estado.Fuentes[$Evento.params.scriptId] = $Evento.params.url }
                'Debugger.paused' { $Estado.Pausa = $Evento.params }
                'Debugger.resumed' { $Estado.Pausa = $null }
            }
        })
    }

    $Clave = "Symbol.for('$($Configuracion.ClaveEjecucion)')"
    if ($Estado.Pausa) {
        $Marco = $Estado.Pausa.callFrames[0]
        $Fuente = $Estado.Fuentes[$Marco.location.scriptId]
        $FuenteJS = ConvertTo-Json -InputObject ([string]$Fuente) -Compress
        $Codigo = "(() => { const clave = $Clave; const detener = globalThis[clave]; if (!detener || detener.origen !== $FuenteJS) return false; const cancelado = detener(true); delete globalThis[clave]; return cancelado; })()"
        $Evaluacion = Invoke-CdpStopOperation 'Debugger.evaluateOnCallFrame' {
            param($Token)
            Invoke-CDP $Socket 'Debugger.evaluateOnCallFrame' @{
                callFrameId = $Marco.callFrameId
                expression = $Codigo
                returnByValue = $true
            } $Token
        }
        if ($Evaluacion.exceptionDetails) {
            throw ($Evaluacion.exceptionDetails | ConvertTo-Json -Depth 10)
        }
        if (!$Evaluacion.result.value -and !$Pausado) {
            throw 'La pausa no corresponde a la ejecucion registrada. Confirma la pila de llamadas antes de usar -Pausado.'
        }
        Invoke-CdpStopOperation 'Debugger.resume' {
            param($Token)
            [void](Invoke-CDP $Socket 'Debugger.resume' @{ terminateOnResume = $true } $Token)
        }
        Write-Host 'Ejecucion pausada detenida.'
    } elseif ($Pausado) {
        throw 'Edge no tiene ninguna ejecucion pausada.'
    } else {
        $Codigo = "globalThis[$Clave]?.() ?? false"
        $Evaluacion = Invoke-CdpStopOperation 'Runtime.evaluate' {
            param($Token)
            Invoke-CDP $Socket 'Runtime.evaluate' @{ expression = $Codigo; returnByValue = $true } $Token
        }
        if ($Evaluacion.exceptionDetails) {
            throw ($Evaluacion.exceptionDetails | ConvertTo-Json -Depth 10)
        }
        if ($Evaluacion.result.value) {
            Write-Host 'Ejecucion detenida.'
        } else {
            Write-Host 'No hay una ejecucion activa iniciada con este cargador.'
        }
    }
} finally {
    $Socket.Dispose()
}
