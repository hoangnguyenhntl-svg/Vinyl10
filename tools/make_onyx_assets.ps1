# Generates the ONYX Music theme assets into assets/images/onyx, the app icon and res_hub icons.
#   powershell -ExecutionPolicy Bypass -File tools\make_onyx_assets.ps1
$root = Split-Path -Parent $PSScriptRoot
Add-Type -AssemblyName System.Drawing
Add-Type -Path @((Join-Path $PSScriptRoot 'PixelArt.cs'), (Join-Path $PSScriptRoot 'OnyxArt.cs')) -ReferencedAssemblies System.Drawing
[Onyx]::Run((Join-Path $root 'assets\images\onyx'), (Join-Path $root 'icon.png'), (Join-Path $root 'res_hub'))
Write-Host "ONYX assets written to assets\images\onyx"
