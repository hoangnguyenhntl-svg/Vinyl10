# Test report

Device: BlackBerry Classic Q20, BB10 10.3.x, rooted, development mode. Evidence = the owner's
reports and `vinyl_log.txt` (2026-11-27). Nothing below is claimed without that evidence.

| Feature | Version | Result | Evidence |
|---|---|---|---|
| Unsigned BAR installs and runs | 1.0–1.4.1 | PASS | owner |
| Playback, track changes | 1.4.1 | PASS | log: media state 2, track titles |
| Real spectrum MP3 | 1.4.1 | PASS (analysis) | log: `[Spectrum] ready 7216 frames` |
| Hub "Đang phát" item | 1.4.0 | PASS | owner: "hub rồi" |
| NowPlaying volume overlay (unlocked) | 1.4.1 | PASS | owner |
| Hub item unread=1 + post_notification (lock screen) | 1.9.1 | PASS | owner 2026-11-28: ONYX icon on the lock screen, tapping it shows the song title |
| Lock screen icon with alerts off (notification_state false) | 1.9.3 | PASS | owner 2026-11-28: "mọi thứ hoạt động tốt" |
| Active Frame live spectrum while minimised | 1.9.3 | PASS | owner 2026-11-28 |
| Track change while locked (volume overlay / keys / headset) | 1.9.3 | PASS | owner 2026-11-28 |
| Active Frame (MultiCover) on lock screen | 1.9.0 | NOT TESTED | approach copied from Weather10 which the owner sees on the lock screen |
| NowPlaying on lock screen | 1.4.1 | FAIL → solved in 1.9.1 via Hub unread item | owner; log shows acquired + metadata + icon exists, so it is OS behaviour, cause unknown |
| 9-slice backgrounds | ≤1.4.1 | FAIL → fixed in 1.4.2 | log: `nineslicemargins` not recognised |
| ONYX UI (1.5.0) | 1.5.0 | FAIL → fixed in 1.5.1 | log: `filterColor` needs bb.cascades 1.3 |
| ONYX UI kit (ChatGPT art, rounded cards) | 1.6.0 | PARTLY | owner screenshots: runs; Now Playing layout and coarse spectrum not like the design |
| Rounded spectrum bars (9-slice) | 1.6.2 | FAIL | owner: spectrum gone (9-slice side margins wider than the bars) |
| Covers on dark square frames | ≤1.6.3 | FAIL | owner: black corners around rounded covers |
| Scene-mockup screens, splash, no bottom nav | 1.7.0 | PARTLY | owner photos: layout OK; no card backgrounds (.amd 9-slice not rendered), menu without background, spectrum a solid wall |
| OxCard backgrounds, new spectrum | 1.7.1 | PASS (with hairlines) | owner photos: cards and gradient spectrum visible; dark hairlines at card corners |
| Playlists, LRC lyrics, EQ presets, Circle visualizer | 1.8.0 | NOT TESTED | CI build only |
| App overall (large Home mini player, prev button) | 1.8.1 | PASS (owner) | owner 2026-11-28: "ứng dụng ok" — individual features not reported one by one |
| FLAC spectrum, M4A "unavailable" state | 1.5.0 | NOT TESTED | |
| Search accent folding, folders, queue edit | 1.5.0 | NOT TESTED | |
| Keyboard shortcuts, trackpad | 1.5.0 | NOT TESTED | trackpad focus traversal not implemented yet |

Still to test per spec M4: 1000+ tracks, long file names, SD removal, corrupt file, calls,
headphones unplug, Bluetooth, restart, CPU/RAM/battery, visualizer fps.
