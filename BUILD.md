# Building ONYX Music (BB10)

The BAR is built by GitHub Actions (`.github/workflows/build-bar.yml`) on every push to `main`:
BlackBerry 10 Native SDK 10.3.1.995 from archive.org, `make Device-Release`, then
`blackberry-nativepackager` (unsigned, development-mode install). Download the `Vinyl-bar`
artifact from the run. Local builds with the NDK hang on the maintainer's PC (antivirus).

## Toolchain notes
- gcc 4.6 / Qt 4.8 / Cascades: no C++11.
- C files (minimp3, dr_flac in `src/decoders.c`) need `QMAKE_CFLAGS += -Wc,-std=gnu99`
  (qcc rejects a bare `-std=gnu99`).
- BlackBerry Hub (UDS) library is `-lunifieddatasourcec`.
- 9-slice `.amd` files must use `nineSliceMarginLeft/Top/Right/Bottom` (one key each).

## Assets
- `powershell -ExecutionPolicy Bypass -File tools\make_onyx_assets.ps1` regenerates the ONYX
  pixel icons, headings, banner, placeholder covers, `icon.png` and `res_hub/` (needs only
  Windows PowerShell + .NET System.Drawing; code in `tools/PixelArt.cs`, `tools/OnyxArt.cs`).
- `tools\repack_bar.ps1` repackages UI-only changes into an existing BAR without CI.

## Install
Device in Development Mode, then sideload the BAR (e.g. Sachesi / blackberry-deploy).
