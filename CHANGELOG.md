# Changelog

## 1.10.0 (untested on device)
- Sleep timer: 15 / 30 / 45 / 60 / 90 min, "stop after this track", off. Home ≡ and Now Playing ⋮
  menus, Settings card (shows the countdown), countdown under the title on Now Playing.
  Player.setSleepTimer / sleepMode / sleepText; 1 s tick only while set. Log: '[Sleep] ...'.
- Visualize: 4th mode "Particles" matching the existing ChatGPT thumbnail viz_t3.png: 24 rays of
  glowing dots (new dot.png) bursting from the centre, distance = real band level, bass at the top,
  magenta left / cyan right; the outer dot turns white on strong peaks.
- BlackBerry Classic trackpad: OxButton, OxListCard, OxTile, OxChip, OxVizThumb, the mini player
  and the EQ preset picker can take trackpad focus (system highlight) and a trackpad click
  activates them; ListViews already supported it. OxFocusSink on every page keeps the first
  highlight off the header (idea from Zalo10). These files now import bb.cascades 1.4 (OS 10.3.1+).
- Battery: in-app spectrum animations stop while minimised, screen off or locked
  (Player.foreground; log '[App] foreground ..'); the Visualize reflection reuses the main bars'
  levels instead of reading the spectrum twice; the Circle and Particles layers are created only
  when that mode is shown (ControlDelegate) instead of existing in every spectrum widget.

## 1.9.3 (confirmed on device by the owner 2026-11-28)
- Active Frame shows a live real spectrum (24 bars) under the cover. Player.coverLevels is
  refreshed every 125 ms only while the app is minimised (Application thumbnail signal) and
  playing an analysed track; it stops in full screen. Log: '[Cover] visualizer on/off'.

## 1.9.2 (confirmed on device, with 1.9.3)
- Owner request: no notification alerts at all. Hub item stays unread=1 (lock screen icon) but
  notification_state is always false (no sound / LED / banner on track change).

## 1.9.1 (untested on device)
- Lock screen attempt #2, from the owner's BBWeather 1.5.0 BAR (shows on the Q20 lock screen):
  it posts a Hub item through the same UDS calls ONYX uses, plus the post_notification
  permission; ONYX deliberately posted unread=0 / notification=false. Now: post_notification
  declared, Hub item unread=1, notification flag only when the track changes.
  Setting 'Hiện trên màn hình khoá' (default on) restores the old quiet behaviour when off.
  Log: '[Hub] item ok unread=.. notify=..'.

## 1.9.0 (untested on device)
- Active Frame 'Đang phát' (cover art, title, artist, play state, progress over the blurred
  cover). Analysis of the owner's Weather10 BAR, which appears on the Q20 lock screen: it uses no
  Hub / notification / NowPlaying API, only Application.setCover(MultiCover { High, Medium }).
  ONYX had no cover at all. Loaded at runtime (MultiCover, falling back to a single SceneCover);
  log lines '[Cover] ...'.

## 1.8.1 (untested on device)
- Home: large mini player (140 px, 112 px cover) placed right under the recent covers.
- Mini player: previous-track button added (prev · play/pause · next) on every screen.

## 1.8.0 (untested on device)
From the owner's photos of 1.7.1 and requests:
- Fix: small dark hairlines at card corners. OxCard now overlaps its pieces (two solid bands +
  corner patches with a solid inner strip) instead of butting them.
- Mini player bigger, like the Home mockup (104 px, 80 px cover, larger text and buttons);
  Home: Playlist tile, 4 recent covers per row.
- Playlists (scene 6): Nhạc yêu thích + user playlists (create, rename, delete, play, shuffle),
  'Thêm vào playlist' from a song's long-press menu and from Now Playing ⋮, remove from playlist.
  Stored in QSettings (src/Playlists.cpp).
- Lyrics (scene 9): <song>.lrc next to the audio file or in a Lyrics sub-folder (UTF-8 or
  Windows-1258), current line highlighted and followed, tap a line to seek (src/Lyrics.cpp).
- Equalizer (scene 7): on/off, preset picker and quick chips using the BB10 system presets
  (MediaPlayer::equalizerPreset, 15 presets). BB10 offers no per-band gains, so no sliders.
- Visualize: ChatGPT neon backdrop with the real spectrum standing on its horizon plus a faint
  reflection; new Circle mode (48 radial bars); ChatGPT mode thumbnails.

## 1.7.1 (untested on device)
From the owner's photos of 1.7.0 on the Q20 (G:\Muzix app bb10\New folder):
- Fix: rounded card backgrounds never appeared (tiles, rows, mini player, menus, thumbnails).
  The .amd 9-slice images do not render on the device; new OxCard = solid colour body + four
  tinted quarter-disc corner images (+ optional 2 px border).
- Fix: the ≡ / ⋮ menus had no background and the dimming layer was invisible.
- Spectrum like the mockups: thin solid bars with wider gaps, colour by position
  (magenta → violet → cyan), no end caps; display curve pow(level, 1.7) for more contrast
  between bands (still the real analysed spectrum).

## 1.7.0 – screens follow the scene mockups (untested on device)
Reference: `G:\Muzix app bb10\Ảnh ChatGPT 22_57_4x … -1..10.png` (owner's 10 scene mockups).
- No bottom navigation bar any more (the Q20 has a hardware Back key). Home has a ≡ menu
  (Thư viện, Đang phát, Visualize, Hàng đợi, Cài đặt); Now Playing has a ⋮ menu.
- Header: centred app logo + "ONYX Music" (Home, Library, Now Playing) or back + left title.
- Home (scene 1): wave banner with live spectrum, 4 tiles with counts (Bài hát, Album,
  Nghệ sĩ, Yêu thích — Playlist comes with milestone B), "Nghe gần đây" row of covers,
  mini player (play/pause + next).
- Now Playing (scene 3): centred rounded cover, centred title/artist, full-width spectrum,
  seek, transport; ♡ and ⋮ in the header.
- Library (scene 4): banner titled "Thư viện", list cards with icon box and counts.
- Albums (scene 5): plain grid of rounded covers with bold title and artist.
- Visualize (scene 8): big spectrum, "< mode >" with page dots, mode thumbnails.
- Settings (scene 10): list cards with icon, subtitle and chevron.
- Splash screen (scene 2) `splash_720.png`.
- Not built yet (no feature behind them): Playlist (scene 6), Equalizer (scene 7),
  Lyrics (scene 9).

## 1.6.4 (untested on device)
- Fix: dark square corners around the rounded covers (owner report). Covers are stored with
  transparent rounded corners, but sat on a square dark frame; frames removed (Now Playing,
  album / artist header), album grid cells are now rounded cards, placeholder covers rounded too.

## 1.6.3 (untested on device)
- Fix: spectrum invisible in 1.6.2 (owner report). The `spec_bar` 9-slice needed 14 px of side
  margins but bars are ~12 px wide. Bars are now a solid body with tinted rounded cap images;
  colour follows the bar height (violet → cyan).

## 1.6.2 (spectrum broken, see 1.6.3)
- Spectrum bars redrawn like the kit: rounded caps and a vertical violet → cyan gradient
  (9-slice `spec_bar`), 1 px height resolution instead of 4 px steps (smoother motion).

## 1.6.1 (untested on device)
- Now Playing re-laid out like the approved kit: cover on the left, title / artist / album ·
  format, heart · lyrics · queue · timer icons and the real spectrum on the right; full-width
  seek; flat transport with a 96 px gradient play button; "⌄" back and "…" menu
  (search, full-screen spectrum, queue). Lyrics and timer stay dimmed until milestone B.

## 1.6.0 – ONYX UI kit (untested on device)
- New look from the approved UI kit (G:\ONYX-UI-Kit.png): ChatGPT-generated line icons,
  neon wave banner, dark purple page background, purple gradient app icon (also Hub icon),
  sunset placeholder cover.
- Rounded 9-slice cards for buttons, list rows, mini-player and bottom navigation;
  gradient round play button; flat transport icons; round seek knob.
- Text titles instead of pixel heading images; Vietnamese bottom-nav labels;
  greeting + library counts on the Home banner (live real spectrum over it while playing).
- Spectrum bars use a magenta → violet → cyan gradient.

## 1.5.1
- Fix: app did not start. `ImageView.filterColor` needs `import bb.cascades 1.3` (BB10 10.3); all QML now imports 1.3. Device log: `"ImageView.filterColor" is not available in bb.cascades 1.2`.

## 1.5.0 – ONYX Music, milestone A (untested on device)
- New ONYX pixel UI (dark neon palette from the ONYX build spec): Home, Library, All songs,
  Albums (2-column grid), Artists, Folders, Favourites, Search, Now Playing, Visualizer,
  Queue, Settings; bottom navigation + mini-player on every screen.
- App renamed "ONYX Music" (package id unchanged, installs over Vinyl).
- Folders view (device / SD card), accent-insensitive Vietnamese search (NFD fold, đ → d),
  recently played list, remove from queue / clear queue (keeps current track), long-press
  menu on tracks (play next, add to queue, favourite), power-saver setting.
- Visualizer: Spectrum Bars and Mirror Bars, full screen on tap. Real spectrum only:
  formats that cannot be analysed (M4A/AAC) show "Phổ âm không khả dụng"; nothing is faked.
- Keyboard: Space play/pause, S shuffle, R repeat, V visualizer; N/B next/previous in the
  player screens.
- Disabled (visible) placeholders for Playlist, LRC, EQ and sleep timer (milestones B/C).

## 1.4.2
- Fix 9-slice `.amd` format (`nineSliceMarginLeft/Top/Right/Bottom`); device log showed every
  `.amd` was rejected before.

## 1.4.1
- Log file `/accounts/1000/shared/misc/vinyl_log.txt`; NowPlaying diagnostics.

## 1.4.0
- BlackBerry Hub item "Đang phát: <title>" (UDS). NowPlaying metadata resent on `acquired()`.

## 1.3.0
- Real audio spectrum for MP3 (minimp3) and FLAC (dr_flac), 24 bands at 20 fps, cached.

## 1.2.0 / 1.1.0
- Pastel "virtual pet" pixel theme (replaced by ONYX in 1.5.0).
