[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')
$Configuracion = Get-CdpConfiguration
$Endpoint = 'http://127.0.0.1:9222/json'

function Get-EdgeStartupTargets {
    try {
        # Una lista sin pestañas también indica que CDP está disponible.
        @{ Pestanas = Invoke-RestMethod -Uri "$Endpoint/list" -TimeoutSec 1 }
    } catch [System.Net.WebException] {
        # Windows PowerShell can report a short request timeout as RequestCanceled.
        if ($_.Exception.Status -notin 'ConnectFailure', 'Timeout', 'RequestCanceled') { throw }
    }
}

$Consulta = Get-EdgeStartupTargets
if ($null -eq $Consulta) {
    $Edge = @(
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
        "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
    ) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (!$Edge) { throw 'No se encontro la instalacion de Microsoft Edge.' }

    $Perfil = Join-Path $env:LOCALAPPDATA 'EdgeDebug'
    Write-Verbose 'Iniciando Edge con CDP en el puerto 9222.'
    Start-Process -FilePath $Edge -WindowStyle Normal -ArgumentList @(
        '--remote-debugging-port=9222'
        '--no-startup-window'
        '--no-first-run'
        "--user-data-dir=`"$Perfil`""
    )

    $Limite = [DateTime]::UtcNow.AddSeconds(20)
    do {
        Start-Sleep -Milliseconds 250
        $Consulta = Get-EdgeStartupTargets
    } until ($null -ne $Consulta -or [DateTime]::UtcNow -ge $Limite)
    if ($null -eq $Consulta) { throw 'Edge no abrio el puerto CDP 9222.' }
}

if ($Consulta.Pestanas | Where-Object { $_.type -eq 'page' -and $_.url -like $Configuracion.FiltroPestana }) {
    return
}

Write-Verbose "Abriendo $($Configuracion.UrlInicial) en Edge."
$NuevaPestana = Invoke-RestMethod -Method Put -Uri "$Endpoint/new?$([uri]::EscapeDataString($Configuracion.UrlInicial))" -TimeoutSec 5
$Limite = [DateTime]::UtcNow.AddSeconds(20)
do {
    $Consulta = Get-EdgeStartupTargets
    $Pestana = $Consulta.Pestanas | Where-Object { $_.id -eq $NuevaPestana.id -and $_.url -like $Configuracion.FiltroPestana }
    if ($Pestana) { return }
    Start-Sleep -Milliseconds 250
} until ([DateTime]::UtcNow -ge $Limite)
throw 'La pestana configurada no termino de abrirse en Edge.'
