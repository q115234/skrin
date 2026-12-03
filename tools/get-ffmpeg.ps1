# Скачивает ffmpeg.exe (сборка BtbN 8.1, GPL) в bin\ — нужен для записи видео и для сборки установщика.
# Downloads ffmpeg.exe (BtbN 8.1 build, GPL) into bin\ — required for video recording and for building the installer.
#
# Почему не самая новая сборка: ffmpeg «master» требует драйвер NVIDIA 610+, а 8.1 работает с NVENC на драйверах 570+.
# Why not the newest build: ffmpeg "master" needs NVIDIA driver 610+, while 8.1 works with NVENC on drivers 570+.
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
$bin = Join-Path $root 'bin'
$url = 'https://github.com/BtbN/FFmpeg-Builds/releases/download/latest/ffmpeg-n8.1-latest-win64-gpl-8.1.zip'
# Запасной ffmpeg 7.1 (gyan.dev, сентябрь 2024, NVIDIA SDK 12.2): NVENC на драйверах 551+, если 8.1 не открыл NVENC.
# Fallback ffmpeg 7.1 (gyan.dev, Sep 2024, NVIDIA SDK 12.2): NVENC on drivers 551+ when 8.1 cannot open NVENC.
# Не 7.1.1 и новее: те собраны с SDK 13 и тоже требуют 570+. / Not 7.1.1+: built with SDK 13, they need 570+ too.
$legacyUrl = 'https://github.com/GyanD/codexffmpeg/releases/download/7.1/ffmpeg-7.1-essentials_build.zip'
$tmp = Join-Path ([IO.Path]::GetTempPath()) ('skrin-ffmpeg-' + [guid]::NewGuid())
New-Item -ItemType Directory -Force $tmp, $bin | Out-Null
try {
    Write-Host "Downloading $url"
    $ProgressPreference = 'SilentlyContinue'
    Invoke-WebRequest -Uri $url -OutFile "$tmp\ffmpeg.zip" -UseBasicParsing
    Expand-Archive "$tmp\ffmpeg.zip" -DestinationPath $tmp -Force
    $exe = Get-ChildItem $tmp -Recurse -Filter ffmpeg.exe | Select-Object -First 1
    Copy-Item $exe.FullName (Join-Path $bin 'ffmpeg.exe') -Force
    Write-Host "OK: $bin\ffmpeg.exe"

    Write-Host "Downloading $legacyUrl"
    $ltmp = Join-Path $tmp 'legacy'
    New-Item -ItemType Directory -Force $ltmp, (Join-Path $bin 'legacy') | Out-Null
    Invoke-WebRequest -Uri $legacyUrl -OutFile "$ltmp\ffmpeg.zip" -UseBasicParsing
    Expand-Archive "$ltmp\ffmpeg.zip" -DestinationPath $ltmp -Force
    $exe = Get-ChildItem $ltmp -Recurse -Filter ffmpeg.exe | Select-Object -First 1
    Copy-Item $exe.FullName (Join-Path $bin 'legacy\ffmpeg.exe') -Force
    Write-Host "OK: $bin\legacy\ffmpeg.exe"
} finally {
    Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
}
