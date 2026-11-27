# ONYX Music (BB10)

Offline music player (dark purple ONYX UI) for the BlackBerry Classic Q20 (BB10 10.3, 720×720), built
with Cascades/QML + C++. Formerly "Vinyl"; the package id `com.vinyl.player10` is kept so new
builds install over old ones.

- Library: songs, albums, artists, folders (device + SD), favourites, recently played,
  accent-insensitive Vietnamese search.
- Playback: bb::multimedia::MediaPlayer, queue (remove / clear), shuffle, repeat,
  BlackBerry Hub "Đang phát" item, system NowPlaying controls.
- Real spectrum (no fake animation): MP3/FLAC decoded a second time in a background thread
  (`src/Spectrum.cpp`), 1024-point FFT, 24 log bands, cached in `~/spectrum`.
- Log: `/accounts/1000/shared/misc/vinyl_log.txt`.

Roadmap (ONYX build spec): B – playlists, LRC lyrics, persistent queue/position, sleep timer;
C – six visualizer modes, own PCM/QSA audio path for a 10-band EQ (spike first).

See BUILD.md, TEST_REPORT.md, CHANGELOG.md.
