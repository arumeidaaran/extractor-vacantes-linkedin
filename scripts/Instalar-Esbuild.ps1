# Instala el ejecutable independiente de esbuild para el cargador de modulos.
$ErrorActionPreference = 'Stop'
$raiz = Split-Path -Parent $PSScriptRoot
$archivoVersion = Join-Path $raiz 'esbuild-version.txt'
if (-not (Test-Path -LiteralPath $archivoVersion -PathType Leaf)) {
    throw "Falta el archivo de configuracion: $archivoVersion"
}
$version = ([string](Get-Content -LiteralPath $archivoVersion -Raw)).Trim()
if ($version -notmatch '\A[0-9]+\.[0-9]+\.[0-9]+\z') {
    throw 'Escribe una version de esbuild con tres numeros separados por puntos en esbuild-version.txt.'
}
$herramientas = Join-Path $raiz '.tools'
$destino = Join-Path $herramientas 'esbuild.exe'

if (Test-Path -LiteralPath $destino -PathType Leaf) {
    try {
        $versionInstalada = & $destino --version
        if ($LASTEXITCODE -eq 0 -and $versionInstalada -eq $version) {
            Write-Host "esbuild $version ya esta listo en $destino"
            return
        }
    } catch {
        Write-Verbose "No se pudo verificar el ejecutable existente: $_"
    }
}

$arquitectura = $env:PROCESSOR_ARCHITEW6432
if (-not $arquitectura) {
    $arquitectura = $env:PROCESSOR_ARCHITECTURE
}
$plataforma = switch ($arquitectura) {
    'AMD64' { 'win32-x64' }
    'ARM64' { 'win32-arm64' }
    'x86' { 'win32-ia32' }
    default { throw "Arquitectura de Windows no compatible: $arquitectura" }
}

$tar = Get-Command tar.exe -CommandType Application
New-Item -ItemType Directory -Path $herramientas -Force | Out-Null
$temporal = Join-Path $herramientas "esbuild-$([guid]::NewGuid())"
$paquete = Join-Path $temporal 'esbuild.tgz'
$ejecutable = Join-Path $temporal 'esbuild.exe'
$respaldo = Join-Path $temporal 'esbuild-anterior.exe'
$url = "https://registry.npmjs.org/@esbuild/$plataforma/-/$plataforma-$version.tgz"

New-Item -ItemType Directory -Path $temporal | Out-Null
try {
    Write-Host "Descargando esbuild $version para $plataforma..."
    $preferenciaProgreso = $ProgressPreference
    try {
        $ProgressPreference = 'SilentlyContinue'
        Invoke-WebRequest -Uri $url -OutFile $paquete -UseBasicParsing -TimeoutSec 60
    } finally {
        $ProgressPreference = $preferenciaProgreso
    }
    & $tar.Source -xf $paquete -C $temporal --strip-components 1 package/esbuild.exe
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath $ejecutable -PathType Leaf)) {
        throw 'No se pudo extraer esbuild.exe.'
    }

    $versionDescargada = & $ejecutable --version
    if ($LASTEXITCODE -ne 0 -or $versionDescargada -ne $version) {
        throw "El ejecutable descargado no devolvio la version esperada ($version)."
    }

    if (Test-Path -LiteralPath $destino -PathType Leaf) {
        [IO.File]::Replace($ejecutable, $destino, $respaldo)
    } else {
        [IO.File]::Move($ejecutable, $destino)
    }
    Write-Host "esbuild $version instalado en $destino"
} finally {
    foreach ($archivo in @($paquete, $ejecutable, $respaldo)) {
        if (Test-Path -LiteralPath $archivo) {
            Remove-Item -LiteralPath $archivo -Force
        }
    }
    Remove-Item -LiteralPath $temporal
}
