# Generates the pixel-art theme assets into assets/images/px (and the app icon).
# Run from anywhere on Windows:  powershell -ExecutionPolicy Bypass -File tools\make_pixel_assets.ps1
$root = Split-Path -Parent $PSScriptRoot
Add-Type -AssemblyName System.Drawing
Add-Type -Path (Join-Path $PSScriptRoot 'PixelArt.cs') -ReferencedAssemblies System.Drawing
[PA]::Run((Join-Path $root 'assets\images\px'), (Join-Path $root 'icon.png'))
Write-Host "Pixel assets written to assets\images\px"
