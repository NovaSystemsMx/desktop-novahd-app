# Prepara los binarios y compila el instalador de Windows.
#
# Requisitos: Flutter (build release ya hecho), yt-dlp y ffmpeg en PATH,
# e Inno Setup 6. Ejecutar desde la raíz del repo:
#   powershell -ExecutionPolicy Bypass -File tool\installer\build.ps1

$ErrorActionPreference = 'Stop'

$root = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$release = Join-Path $root 'build\windows\x64\runner\Release'
$iss = Join-Path $PSScriptRoot 'NovaHub.iss'
$binDir = Join-Path $PSScriptRoot 'bin'
$licDir = Join-Path $PSScriptRoot 'licenses'
$thirdParty = Join-Path $PSScriptRoot 'third-party'
$dist = Join-Path $root 'dist'

$iscc = Join-Path $env:LOCALAPPDATA 'Programs\Inno Setup 6\ISCC.exe'
if (-not (Test-Path $iscc)) {
  $iscc = 'C:\Program Files (x86)\Inno Setup 6\ISCC.exe'
}
if (-not (Test-Path $iscc)) {
  throw 'No se encontró ISCC.exe. Instala Inno Setup 6 con: winget install JRSoftware.InnoSetup'
}
if (-not (Test-Path $release)) {
  throw "Falta el build release. Ejecuta antes: flutter build windows --release"
}

$yt = (Get-Command yt-dlp -ErrorAction Stop).Source
$ff = (Get-Command ffmpeg -ErrorAction Stop).Source

New-Item -ItemType Directory -Force -Path $binDir, $licDir, $dist | Out-Null

Copy-Item $yt (Join-Path $binDir 'yt-dlp.exe') -Force
Copy-Item $ff (Join-Path $binDir 'ffmpeg.exe') -Force

$ytVersion = (& $yt --version | Select-Object -First 1)
$ffVersion = (& $ff -version 2>&1 | Select-Object -First 1)
$ffCommit = '089a48eb36'
if ($ffVersion -match 'g([0-9a-f]{8,})') { $ffCommit = $Matches[1] }

$pubspec = Get-Content (Join-Path $root 'pubspec.yaml') -Raw
if ($pubspec -notmatch '(?m)^version:\s*([0-9]+\.[0-9]+\.[0-9]+)') {
  throw 'No se pudo leer la versión de pubspec.yaml'
}
$appVersion = $Matches[1]

$ffLicense = Join-Path (Split-Path (Split-Path $ff)) 'LICENSE.txt'
if (Test-Path $ffLicense) {
  Copy-Item $ffLicense (Join-Path $licDir 'FFmpeg-GPLv3.txt') -Force
}
Copy-Item (Join-Path $thirdParty 'yt-dlp-UNLICENSE.txt') (Join-Path $licDir 'yt-dlp-UNLICENSE.txt') -Force

@"
NovaHub incluye estos binarios de terceros:

yt-dlp $ytVersion
- Licencia: Unlicense (dominio público).
- Código: https://github.com/yt-dlp/yt-dlp
- Licencia: https://github.com/yt-dlp/yt-dlp/blob/master/LICENSE

FFmpeg $ffVersion
- Licencia: GPLv3 (build de Gyan Doshi con --enable-gpl --enable-version3).
- Código fuente de la versión incluida:
  https://github.com/FFmpeg/FFmpeg/tree/$ffCommit
- Scripts del build: https://github.com/GyanD/codexffmpeg
- Oferta de código fuente: https://github.com/NovaSystemsMx/desktop-novahd-app/issues
"@ | Set-Content (Join-Path $licDir 'TERCEROS.txt') -Encoding UTF8

& $iscc "/DMyAppVersion=$appVersion" $iss
if ($LASTEXITCODE -ne 0) { throw "ISCC falló con código $LASTEXITCODE" }

Get-ChildItem $dist | Select-Object Name, Length, LastWriteTime
