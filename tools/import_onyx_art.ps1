# Imports the ChatGPT ONYX art (tools/art_onyx) into an asset folder (default assets/images/onyx).
#   powershell -ExecutionPolicy Bypass -File tools\import_onyx_art.ps1 [-Out <dir>] [-Icon <icon.png>] [-Hub <res_hub dir>]
param([string]$Out = "", [string]$Icon = "", [string]$Hub = "")
$root = Split-Path -Parent $PSScriptRoot
$art = Join-Path $PSScriptRoot 'art_onyx'
if ($Out -eq '') { $Out = Join-Path $root 'assets\images\onyx' }
if ($Icon -eq '') { $Icon = Join-Path $root 'icon.png' }
if ($Hub -eq '') { $Hub = Join-Path $root 'res_hub' }
New-Item -ItemType Directory -Force $Out | Out-Null
Add-Type -AssemblyName System.Drawing
Add-Type -Path (Join-Path $PSScriptRoot 'OnyxImport.cs') -ReferencedAssemblies System.Drawing

$a = @('menu','search','back','home', 'song','album','artist','playlist', 'heart_off','heart','folder','tag', 'settings','keyboard','storage','more')
$b = @('shuffle','prev','play','pause', 'next','repeat','repeat1','plus', 'down','left','right','eq', 'visual','lyrics','timer','queue')
[OnyxImport]::Icons((Join-Path $art 'icons_a.png'), $Out, [string[]]$a)
[OnyxImport]::Icons((Join-Path $art 'icons_b.png'), $Out, [string[]]$b)
[OnyxImport]::VectorIcons($Out)
# 'player' tab = play icon
Copy-Item (Join-Path $Out 'o_play.png') (Join-Path $Out 'o_player.png') -Force
Copy-Item (Join-Path $Out 'os_play.png') (Join-Path $Out 'os_player.png') -Force

[OnyxImport]::Picture((Join-Path $art 'banner.png'), (Join-Path $Out 'banner.png'), 688, 132, 0.32, 0.36)
[OnyxImport]::ShadeLeft((Join-Path $Out 'banner.png'), 0.62, 215)
# 512x512 (power of two): stretched over the page by an ImagePaint
[OnyxImport]::Picture((Join-Path $art 'background.png'), (Join-Path $Out 'bg.png'), 512, 512, 0.0, 1.0)
[OnyxImport]::Picture((Join-Path $art 'cover.png'), (Join-Path $Out 'o_nocover.png'), 256, 256, 0.0, 1.0)
[OnyxImport]::Picture((Join-Path $art 'cover.png'), (Join-Path $Out 'o_nocover_t.png'), 64, 64, 0.0, 1.0)
[OnyxImport]::AppIcon((Join-Path $art 'appicon.png'), $Icon, $Hub)

# rounded cards + play circle
[OnyxImport]::Card($Out, 'card', '#1C1633', 235, '#2E2650', 1.5, 14)
[OnyxImport]::Card($Out, 'card_sel', '#2B1F55', 245, '#A855F7', 2, 14)
[OnyxImport]::Card($Out, 'card_press', '#1C1633', 235, '#00DDF5', 2, 14)
[OnyxImport]::Card($Out, 'pill_sel', '#7C3AED', 255, $null, 0, 14)
[OnyxImport]::BarCaps($Out)
[OnyxImport]::Circle($Out, 'play_circle', 96, '#C026D3', '#7C3AED')
Write-Host "ONYX art imported into $Out"

# rounded corners on the placeholder covers (same look as the C++ cover cache)
[OnyxImport]::RoundCorners((Join-Path $Out 'o_nocover.png'), 16)
[OnyxImport]::RoundCorners((Join-Path $Out 'o_nocover_t.png'), 8)

# scene mockup extras: header logo, vertical "more", palette icon, visualizer thumbnails, splash
Add-Type -Path (Join-Path $PSScriptRoot 'OnyxScenes.cs') -ReferencedAssemblies System.Drawing
[OnyxScenes]::Logo($Icon, $Out)
[OnyxScenes]::RotateIcon($Out, 'more', 'more_v')
[OnyxScenes]::Palette($Out)
[OnyxScenes]::Splash((Join-Path $art 'background.png'), $Icon, (Join-Path (Split-Path -Parent $Icon) 'splash_720.png'))
[OnyxScenes]::Corners($Out)
[OnyxScenes]::VizArt((Join-Path $art 'viz_backdrop.png'), (Join-Path $art 'viz_thumbs.png'), $Out)
