[CmdletBinding()]
param(
    [string]$IdPestana,

    # Usar solo cuando la pila de llamadas muestra el script que se quiere detener.
    [switch]$Pausado
)

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')

$Configuracion = Leer-ConfiguracionCDP
$Destino = Obtener-WebSocketDestino $IdPestana $Configuracion.FiltroPestana
$Socket = [System.Net.WebSockets.ClientWebSocket]::new()
$Limite = [Threading.CancellationTokenSource]::new(5000)
try {
    [void]$Socket.ConnectAsync($Destino, $Limite.Token).GetAwaiter().GetResult()
    $Estado = @{ Pausa = $null; Fuentes = @{} }
    [void](Invoke-CDP $Socket 'Debugger.enable' @{} $Limite.Token -AlEvento {
        param($Evento)
        switch ($Evento.method) {
            'Debugger.scriptParsed' { $Estado.Fuentes[$Evento.params.scriptId] = $Evento.params.url }
            'Debugger.paused' { $Estado.Pausa = $Evento.params }
            'Debugger.resumed' { $Estado.Pausa = $null }
        }
    })

    $Clave = "Symbol.for('$($Configuracion.ClaveEjecucion)')"
    if ($Estado.Pausa) {
        $Marco = $Estado.Pausa.callFrames[0]
        $Fuente = $Estado.Fuentes[$Marco.location.scriptId]
        $FuenteJS = ConvertTo-Json -InputObject ([string]$Fuente) -Compress
        $Codigo = "(() => { const clave = $Clave; const detener = globalThis[clave]; if (!detener || detener.origen !== $FuenteJS) return false; const cancelado = detener(true); delete globalThis[clave]; return cancelado; })()"
        $Evaluacion = Invoke-CDP $Socket 'Debugger.evaluateOnCallFrame' @{
            callFrameId = $Marco.callFrameId
            expression = $Codigo
            returnByValue = $true
        } $Limite.Token
        if ($Evaluacion.exceptionDetails) {
            throw ($Evaluacion.exceptionDetails | ConvertTo-Json -Depth 10)
        }
        if (!$Evaluacion.result.value -and !$Pausado) {
            throw 'La pausa no corresponde a la ejecucion registrada. Confirma la pila de llamadas antes de usar -Pausado.'
        }
        [void](Invoke-CDP $Socket 'Debugger.resume' @{ terminateOnResume = $true } $Limite.Token)
        Write-Host 'Ejecucion pausada detenida.'
    } elseif ($Pausado) {
        throw 'Edge no tiene ninguna ejecucion pausada.'
    } else {
        $Codigo = "globalThis[$Clave]?.() ?? false"
        $Resultado = Invoke-JavaScript $Socket $Codigo $true $Limite.Token
        if ($Resultado.value) {
            Write-Host 'Ejecucion detenida.'
        } else {
            Write-Host 'No hay una ejecucion activa iniciada con este cargador.'
        }
    }
} finally {
    $Socket.Dispose()
    $Limite.Dispose()
}
