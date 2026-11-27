# Imports the ChatGPT (Codex image generation) art in tools/art into assets/images/px.
#   powershell -ExecutionPolicy Bypass -File tools\import_art.ps1
$root = Split-Path -Parent $PSScriptRoot
$art = Join-Path $PSScriptRoot 'art'
$px = Join-Path $root 'assets\images\px'
Add-Type -AssemblyName System.Drawing
Add-Type -Path (Join-Path $PSScriptRoot 'ImportArt.cs') -ReferencedAssemblies System.Drawing

# room scene: drop the empty top wall (rows < 280), 720 px wide; prints the picture-frame rectangle
[ImportArt]::Room((Join-Path $art 'room.png'), (Join-Path $px 'room.png'), 280, 720, 352, 633)

# icon sheet (row by row)
$names = @('g_shuffle', 'g_prev', 'g_play', 'g_pause',
           'g_next', 'g_repeat', 'g_heart_on', 'g_heart_off',
           'g_album', 'g_artist', 'g_song', 'g_now',
           'g_search', 'g_refresh', 'g_back', 'g_spark')
[ImportArt]::Icons((Join-Path $art 'icons.png'), $px, [string[]]$names, 4, 4, 44)
[ImportArt]::Tint((Join-Path $px 'g_spark.png'), (Join-Path $px 'g_spark_pink.png'), '#F29BB5')
[ImportArt]::Tint((Join-Path $px 'g_spark.png'), (Join-Path $px 'g_spark_lav.png'), '#CDB9E0')
[ImportArt]::Tint((Join-Path $px 'g_spark.png'), (Join-Path $px 'g_spark_mint.png'), '#B3D6A4')
Write-Host "Imported art into assets\images\px"
