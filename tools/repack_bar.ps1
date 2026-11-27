# Re-packages an existing unsigned Vinyl.bar with the current assets/ (QML + images), icon and
# bar-descriptor.xml from this repo, reusing the compiled Vinyl.so from the old BAR.
# Only valid for UI-only changes (no C++ change). Otherwise build through GitHub Actions.
#
#   powershell -ExecutionPolicy Bypass -File tools\repack_bar.ps1 -OldBar G:\Vinyl.bar -OutBar G:\Vinyl-pixel.bar -Version 1.1.0.1
param(
    [Parameter(Mandatory = $true)][string]$OldBar,
    [Parameter(Mandatory = $true)][string]$OutBar,
    [string]$Version = "",
    [string]$Theme = "bright"
)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Add-Type -AssemblyName System.IO.Compression
Add-Type -AssemblyName System.IO.Compression.FileSystem
$utf8 = New-Object System.Text.UTF8Encoding $false

function Get-Digest([byte[]]$bytes) {
    $h = [System.Security.Cryptography.SHA512]::Create().ComputeHash($bytes)
    return [Convert]::ToBase64String($h).TrimEnd('=').Replace('+', '-').Replace('/', '_')
}
function Read-Entry($zip, [string]$name) {
    $e = $zip.GetEntry($name)
    if ($null -eq $e) { throw "entry $name not found in $OldBar" }
    $s = $e.Open(); $ms = New-Object System.IO.MemoryStream; $s.CopyTo($ms); $s.Dispose()
    return $ms.ToArray()
}

# ---- read what we keep from the old BAR ----
$old = [System.IO.Compression.ZipFile]::OpenRead((Resolve-Path $OldBar))
$manifest = $utf8.GetString((Read-Entry $old 'META-INF/MANIFEST.MF'))
$soBytes = Read-Entry $old 'native/Vinyl.so'
$qmBytes = Read-Entry $old 'native/qm/Vinyl.qm'
$old.Dispose()

# ---- collect files (ordered like the NDK packager does) ----
$files = New-Object System.Collections.ArrayList
[void]$files.Add(@{ name = 'native/bar-descriptor.xml'; bytes = [IO.File]::ReadAllBytes((Join-Path $root 'bar-descriptor.xml')) })
[void]$files.Add(@{ name = 'native/icon.png'; bytes = [IO.File]::ReadAllBytes((Join-Path $root 'icon.png')) })
$assetDir = (Resolve-Path (Join-Path $root 'assets')).Path
$assetRel = Get-ChildItem $assetDir -Recurse -File | Where-Object { $_.Name -ne '.assets.index' } |
    ForEach-Object { $_.FullName.Substring($assetDir.Length + 1).Replace('\', '/') }
$assetRel = [string[]]$assetRel
[Array]::Sort($assetRel, [StringComparer]::OrdinalIgnoreCase)
foreach ($r in $assetRel) {
    [void]$files.Add(@{ name = "native/assets/$r"; bytes = [IO.File]::ReadAllBytes((Join-Path $assetDir $r)) })
}
[void]$files.Add(@{ name = 'native/qm/Vinyl.qm'; bytes = $qmBytes })
[void]$files.Add(@{ name = 'native/Vinyl.so'; bytes = $soBytes; type = 'Qnx/Elf' })
$index = "1`n" + $assetRel.Count + "`n" + (($assetRel) -join "`n") + "`n"
[void]$files.Add(@{ name = 'native/assets/.assets.index'; bytes = $utf8.GetBytes($index) })

# ---- manifest: keep the header, refresh theme/version, rebuild the asset digests ----
$header = $manifest.Substring(0, $manifest.IndexOf('Archive-Asset-Name:'))
$header = [regex]::Replace($header, 'CASCADES_THEME=\w+', "CASCADES_THEME=$Theme")
if ($Version -ne '') {
    $vid = 'test' + [Convert]::ToBase64String($utf8.GetBytes($Version.PadRight(17))).TrimEnd('=')
    $header = [regex]::Replace($header, '(?m)^(Package-Version|Application-Version): .*$', "`$1: $Version")
    $header = [regex]::Replace($header, '(?m)^(Package-Version-Id|Application-Version-Id): .*$', "`$1: $vid")
}
$sb = New-Object System.Text.StringBuilder
[void]$sb.Append($header)
foreach ($f in $files) {
    [void]$sb.Append("Archive-Asset-Name: $($f.name)`n")
    [void]$sb.Append("Archive-Asset-SHA-512-Digest: $(Get-Digest $f.bytes)`n")
    if ($f.type) { [void]$sb.Append("Archive-Asset-Type: $($f.type)`n") }
    [void]$sb.Append("`n")
}
$manifestOut = $sb.ToString().TrimEnd("`n") + "`n"

# ---- write the new BAR ----
if (Test-Path $OutBar) { Remove-Item -LiteralPath $OutBar -Force -Confirm:$false }
$fs = [IO.File]::Open($OutBar, [IO.FileMode]::CreateNew)
$zip = New-Object System.IO.Compression.ZipArchive($fs, [System.IO.Compression.ZipArchiveMode]::Create)
function Add-Entry($zip, [string]$name, [byte[]]$bytes) {
    $e = $zip.CreateEntry($name, [System.IO.Compression.CompressionLevel]::Optimal)
    $s = $e.Open(); $s.Write($bytes, 0, $bytes.Length); $s.Dispose()
}
Add-Entry $zip 'META-INF/MANIFEST.MF' $utf8.GetBytes($manifestOut)
foreach ($f in $files) { Add-Entry $zip $f.name $f.bytes }
$zip.Dispose(); $fs.Dispose()
Write-Host "Wrote $OutBar ($($files.Count) files)"
