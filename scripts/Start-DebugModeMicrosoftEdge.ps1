[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'cdp.ps1')
$Configuracion = Get-CdpConfiguration
$Endpoint = 'http://127.0.0.1:9222/json'

function Get-EdgeTarget {
    try {
        Invoke-RestMethod -Uri "$Endpoint/list" -TimeoutSec 1
    } catch [System.Net.WebException] {
        # Windows PowerShell can report a short request timeout as RequestCanceled.
        if ($_.Exception.Status -notin 'ConnectFailure', 'Timeout', 'RequestCanceled') { throw }
    }
}

$Destinos = Get-EdgeTarget
if ($null -eq $Destinos) {
    $Edge = @(
        "${env:ProgramFiles(x86)}\Microsoft\Edge\Application\msedge.exe"
        "$env:ProgramFiles\Microsoft\Edge\Application\msedge.exe"
        "$env:LOCALAPPDATA\Microsoft\Edge\Application\msedge.exe"
    ) | Where-Object { Test-Path -LiteralPath $_ -PathType Leaf } | Select-Object -First 1
    if (!$Edge) { throw 'No se encontro la instalacion de Microsoft Edge.' }

    $Perfil = Join-Path $env:LOCALAPPDATA 'EdgeDebug'
    Write-Host 'Iniciando Edge con CDP en el puerto 9222.'
    Start-Process -FilePath $Edge -WindowStyle Normal -ArgumentList @(
        '--remote-debugging-port=9222'
        "--user-data-dir=`"$Perfil`""
    )

    $Limite = [DateTime]::UtcNow.AddSeconds(20)
    do {
        Start-Sleep -Milliseconds 250
        $Destinos = Get-EdgeTarget
    } until ($null -ne $Destinos -or [DateTime]::UtcNow -ge $Limite)
    if ($null -eq $Destinos) { throw 'Edge no abrio el puerto CDP 9222.' }
}

if ($Destinos | Where-Object { $_.type -eq 'page' -and $_.url -like $Configuracion.FiltroPestana }) {
    return
}

Write-Host "Abriendo $($Configuracion.UrlInicial) en el perfil de depuracion."
$NuevaPestana = Invoke-RestMethod -Method Put -Uri "$Endpoint/new?$([uri]::EscapeDataString($Configuracion.UrlInicial))" -TimeoutSec 5
$Limite = [DateTime]::UtcNow.AddSeconds(20)
do {
    $Destinos = Get-EdgeTarget
    $Pestana = $Destinos | Where-Object { $_.id -eq $NuevaPestana.id -and $_.url -like $Configuracion.FiltroPestana }
    if ($Pestana) { return }
    Start-Sleep -Milliseconds 250
} until ([DateTime]::UtcNow -ge $Limite)
throw 'La pestana configurada no termino de abrirse en Edge.'
