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
- Since 1.6.0 the art is ChatGPT-generated (Codex CLI image tool). Source images are kept in
  `tools/art_onyx/` (two 4×4 white-on-black icon sheets, banner, background, app icon, cover).
  `powershell -ExecutionPolicy Bypass -File tools\import_onyx_art.ps1` converts them into
  `assets/images/onyx` (icons luminance→alpha at 48/32 px, banner 688×132, bg 512×512,
  rounded card 9-slices, gradient play circle), `icon.png` and `res_hub/`. Code: `tools/OnyxImport.cs`.
  Optional `-Out/-Icon/-Hub` write to a staging folder instead.
- `tools\make_onyx_assets.ps1` (old pixel art) is obsolete: running it would overwrite the icons.
- `tools\repack_bar.ps1` repackages UI-only changes into an existing BAR without CI.

## Install
Device in Development Mode, then sideload the BAR (e.g. Sachesi / blackberry-deploy).
