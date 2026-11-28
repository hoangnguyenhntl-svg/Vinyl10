import bb.cascades 1.3
import bb.system 1.2

// ONYX Music - navigation root + Home screen.
NavigationPane {
    id: nav
    peekEnabled: false

    // Active Frame "Đang phát" (app switcher and, as with Weather10, the lock screen).
    // Loaded defensively: a failure only logs, the app keeps running.
    onCreationCompleted: {
        var c = coverMultiDef.createObject();
        if (c) {
            Application.setCover(c);
            console.log("[Cover] MultiCover set");
        } else {
            c = coverSingleDef.createObject();
            if (c) {
                Application.setCover(c);
                console.log("[Cover] SceneCover set (MultiCover unavailable)");
            } else {
                console.log("[Cover] no cover could be created");
            }
        }
    }    backButtonsVisible: false

    // ---------- navigation helpers (pages get .nav = this pane) ----------
    function pushPage(def) {
        var p = def.createObject();
        p.nav = nav;
        nav.push(p);
        return p;
    }
    function goTab(name) {
        if (name == "home") {
            if (nav.top != home) nav.navigateTo(home);
            return;
        }
        if (nav.top && nav.top.tabName == name) return;
        if (name == "player" && !player.hasCurrent) return;
        if (nav.top != home) nav.navigateTo(home);
        if (name == "library") pushPage(libraryDef);
        else if (name == "player") pushPage(nowDef);
        else if (name == "visual") pushPage(visualDef);
        else if (name == "settings") pushPage(settingsDef);
        else if (name == "playlists") pushPage(playlistsDef);
        else if (name == "eq") pushPage(eqDef);
    }
    function openNowPlaying() {
        if (!player.hasCurrent) return;
        if (nav.top && nav.top.tabName == "player") return;
        pushPage(nowDef);
    }
    function openSearch() {
        if (nav.top && nav.top.tabName == "search") return;
        pushPage(searchDef);
    }
    function openTracks(mode, arg, title) {
        var p = pushPage(tracksDef);
        p.load(mode, arg, title);
    }
    function openGroups(mode) {
        var p = pushPage(groupsDef);
        p.load(mode);
    }
    function openAlbums() {
        pushPage(albumsDef);
    }
    function openPlaylists() {
        if (nav.top && nav.top.tabName == "playlists") return;
        pushPage(playlistsDef);
    }
    function openPlaylist(name) {
        var p = pushPage(tracksDef);
        p.load(name == "" ? "favs" : "playlist", name, name == "" ? "Nhạc yêu thích" : name);
    }
    function openEq() {
        if (nav.top && nav.top.tabName == "eq") return;
        pushPage(eqDef);
    }
    function openLyrics() {
        if (!player.hasCurrent) return;
        if (nav.top && nav.top.tabName == "lyrics") return;
        pushPage(lyricsDef);
    }    // ---------- add a track to a playlist (long press menu, Now Playing ⋮) ----------
    property string addPath: ""
    function addToPlaylist(path) {
        if (!path) return;
        nav.addPath = path;
        var all = playlists.all;
        addDialog.clearList();
        for (var i = 0; i < all.length; ++i) addDialog.appendItem(all[i].name);
        addDialog.appendItem("+ Playlist mới…");
        addDialog.show();
    }
    function openQueue() {
        if (nav.top && nav.top.tabName == "queue") return;
        pushPage(queueDef);
    }
    // ---------- sleep timer (Home ≡, Now Playing ⋮, Settings) ----------
    property variant sleepChoices: [15, 30, 45, 60, 90, -1, 0]
    function openSleep() {
        sleepDialog.clearList();
        sleepDialog.appendItem("15 phút");
        sleepDialog.appendItem("30 phút");
        sleepDialog.appendItem("45 phút");
        sleepDialog.appendItem("60 phút");
        sleepDialog.appendItem("90 phút");
        sleepDialog.appendItem("Dừng sau bài này");
        sleepDialog.appendItem("Tắt hẹn giờ");
        sleepDialog.body = player.sleepMode == 0 ? "Nhạc sẽ tạm dừng sau thời gian bạn chọn" : ("Đang hẹn: " + player.sleepText);
        sleepDialog.show();
    }

    onPopTransitionEnded: page.destroy()
    onNavigateToTransitionEnded: {
        for (var i = 0; i < pages.length; ++i) pages[i].destroy();
    }

    // global keyboard shortcuts (spec): Space play/pause, S shuffle, R repeat, V visualizer
    shortcuts: [
        Shortcut {
            key: "Space"
            onTriggered: player.toggle()
        },
        Shortcut {
            key: "S"
            onTriggered: player.toggleShuffle()
        },
        Shortcut {
            key: "R"
            onTriggered: player.cycleRepeat()
        },
        Shortcut {
            key: "V"
            onTriggered: nav.goTab("visual")
        }
    ]

    attachedObjects: [
        SystemListDialog {
            id: sleepDialog
            title: "Hẹn giờ tắt nhạc"
            confirmButton.label: "Chọn"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value != SystemUiResult.ConfirmButtonSelection) return;
                var sel = sleepDialog.selectedIndices;
                if (sel.length == 0) return;
                var m = nav.sleepChoices[sel[0]];
                player.setSleepTimer(m);
                addToast.body = m == 0 ? "Đã tắt hẹn giờ" : (m < 0 ? "Nhạc sẽ dừng sau bài này" : ("Nhạc sẽ dừng sau " + m + " phút"));
                addToast.show();
            }
        },
        SystemListDialog {
            id: addDialog
            title: "Thêm vào playlist"
            confirmButton.label: "Thêm"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value != SystemUiResult.ConfirmButtonSelection) return;
                var sel = addDialog.selectedIndices;
                if (sel.length == 0) return;
                var all = playlists.all;
                if (sel[0] >= all.length) {
                    newDialog.show();
                    return;
                }
                var name = all[sel[0]].name;
                addToast.body = playlists.add(name, nav.addPath) ? ("Đã thêm vào \"" + name + "\"") : ("Bài này đã có trong \"" + name + "\"");
                addToast.show();
            }
        },
        SystemPrompt {
            id: newDialog
            title: "Playlist mới"
            body: "Nhập tên playlist"
            confirmButton.label: "Tạo và thêm"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value != SystemUiResult.ConfirmButtonSelection) return;
                var n = newDialog.inputFieldTextEntry();
                if (playlists.create(n)) {
                    playlists.add(n, nav.addPath);
                    addToast.body = "Đã tạo \"" + n + "\" và thêm bài hát";
                } else {
                    addToast.body = "Tên trống hoặc đã có playlist này";
                }
                addToast.show();
            }
        },
        SystemToast {
            id: addToast
        },
        ComponentDefinition {
            id: coverMultiDef
            source: "OxCoverMulti.qml"
        },
        ComponentDefinition {
            id: coverSingleDef
            source: "OxCoverSingle.qml"
        },
        ComponentDefinition {
            id: libraryDef
            source: "OxLibrary.qml"
        },
        ComponentDefinition {
            id: tracksDef
            source: "OxTracks.qml"
        },
        ComponentDefinition {
            id: albumsDef
            source: "OxAlbums.qml"
        },
        ComponentDefinition {
            id: groupsDef
            source: "OxGroups.qml"
        },
        ComponentDefinition {
            id: searchDef
            source: "OxSearch.qml"
        },
        ComponentDefinition {
            id: nowDef
            source: "OxNow.qml"
        },
        ComponentDefinition {
            id: visualDef
            source: "OxVisual.qml"
        },
        ComponentDefinition {
            id: queueDef
            source: "OxQueue.qml"
        },
        ComponentDefinition {
            id: playlistsDef
            source: "OxPlaylists.qml"
        },
        ComponentDefinition {
            id: eqDef
            source: "OxEq.qml"
        },
        ComponentDefinition {
            id: lyricsDef
            source: "OxLyrics.qml"
        },
        ComponentDefinition {
            id: settingsDef
            source: "OxSettings.qml"
        }
    ]

    // ======================= HOME (scene 1) =======================
    //   [≡]   [logo] ONYX Music   [search]
    //   neon wave banner (real spectrum over it while playing)
    //   Bài hát | Album | Nghệ sĩ | Yêu thích   (rounded tiles with counts)
    //   Nghe gần đây: row of rounded covers
    //   mini player
    Page {
        id: home
        property string tabName: "home"
        property int recentCount: 0
        property bool menuOpen: false
        actionBarVisibility: ChromeVisibility.Hidden

        function reloadRecent() {
            recentModel.clear();
            recentModel.append(library.tracksByPaths(player.recent));
            home.recentCount = recentModel.size();
        }
        function fmt(n) {
            // 1248 -> "1.248"
            var s = "" + n;
            var out = "";
            while (s.length > 3) {
                out = "." + s.substr(s.length - 3) + out;
                s = s.substr(0, s.length - 3);
            }
            return s + out;
        }
        onCreationCompleted: {
            library.libraryChanged.connect(home.reloadRecent);
            player.recentChanged.connect(home.reloadRecent);
            home.reloadRecent();
        }

        Container {
            OxFocusSink {}
            background: pageBg.imagePaint
            attachedObjects: [
                ImagePaintDefinition {
                    id: pageBg
                    imageSource: "asset:///images/onyx/bg.png"
                }
            ]
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layout: DockLayout {}

            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill

                OxHeader {
                    logo: true
                    titleText: "ONYX Music"
                    backIcon: "asset:///images/onyx/o_menu.png"
                    onBack: home.menuOpen = !home.menuOpen
                    onSearch: nav.openSearch()
                }

                // neon wave banner
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    leftPadding: 16
                    rightPadding: 16
                    topPadding: 2
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 104
                        layout: DockLayout {}
                        ImageView {
                            imageSource: "asset:///images/onyx/banner.png"
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Fill
                            scalingMethod: ScalingMethod.AspectFill
                            opacity: player.playing && player.spectrumReady ? 0.4 : 1.0
                        }
                        Container {
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Bottom
                            leftPadding: 24
                            rightPadding: 24
                            bottomPadding: 6
                            OxSpectrum {
                                maxH: 88
                                active: nav.top == home
                            }
                        }
                    }
                }

                // empty library
                Container {
                    visible: library.trackCount == 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    leftPadding: 16
                    rightPadding: 16
                    topPadding: 16
                    Label {
                        text: library.scanning ? "Đang quét nhạc…" : "Chưa có nhạc. Chép MP3 / FLAC / M4A vào thư mục Music trên máy hoặc thẻ nhớ rồi bấm Quét nhạc."
                        multiline: true
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6
                    }
                    OxButton {
                        topMargin: 10
                        icon: "asset:///images/onyx/o_refresh.png"
                        text: library.scanning ? "Đang quét…" : "Quét nhạc"
                        active: !library.scanning
                        onClicked: library.rescan()
                    }
                }

                // four tiles
                Container {
                    visible: library.trackCount > 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    leftPadding: 16
                    rightPadding: 16
                    topPadding: 12
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxTile {
                        icon: "asset:///images/onyx/o_song.png"
                        text: "Bài hát"
                        count: home.fmt(library.trackCount)
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openTracks("all", "", "")
                    }
                    OxTile {
                        leftMargin: 10
                        icon: "asset:///images/onyx/o_album.png"
                        text: "Album"
                        count: home.fmt(library.albumCount)
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openAlbums()
                    }
                    OxTile {
                        leftMargin: 10
                        icon: "asset:///images/onyx/o_artist.png"
                        text: "Nghệ sĩ"
                        count: home.fmt(library.artistCount)
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openGroups("artist")
                    }
                    OxTile {
                        leftMargin: 10
                        icon: "asset:///images/onyx/o_playlist.png"
                        text: "Playlist"
                        count: home.fmt(playlists.count + 1)
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: nav.openPlaylists()
                    }
                }

                // recently played: row of covers
                Label {
                    visible: library.trackCount > 0
                    text: "Nghe gần đây"
                    topMargin: 14
                    bottomMargin: 6
                    translationX: 20
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 8
                    textStyle.fontWeight: FontWeight.Bold
                }
                Container {
                    visible: library.trackCount > 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 158
                    leftPadding: 16
                    rightPadding: 16
                    layout: DockLayout {}
                    Label {
                        visible: home.recentCount == 0
                        text: "Chưa nghe bài nào"
                        horizontalAlignment: HorizontalAlignment.Left
                        verticalAlignment: VerticalAlignment.Top
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.5
                    }
                    ListView {
                        id: recentList
                        horizontalAlignment: HorizontalAlignment.Fill
                        preferredHeight: 158
                        scrollIndicatorMode: ScrollIndicatorMode.None
                        layout: StackListLayout {
                            orientation: LayoutOrientation.LeftToRight
                        }
                        dataModel: ArrayDataModel {
                            id: recentModel
                        }
                        listItemComponents: [
                            ListItemComponent {
                                Container {
                                    id: rc
                                    rightPadding: 18
                                    ImageView {
                                        imageSource: ListItemData.cover ? ListItemData.cover : "asset:///images/onyx/o_nocover.png"
                                        preferredWidth: 158
                                        preferredHeight: 158
                                        scalingMethod: ScalingMethod.AspectFit
                                        opacity: rc.ListItem.active ? 0.6 : 1.0
                                    }
                                }
                            }
                        ]
                        onTriggered: {
                            var list = [];
                            for (var i = 0; i < recentModel.size(); ++i) list.push(recentModel.value(i));
                            player.playTracks(list, indexPath[0]);
                        }
                    }
                }

                // large mini player right under the recent covers
                OxMini {
                    big: true
                    topPadding: 12
                    onOpenNow: nav.openNowPlaying()
                }
                Container {
                    verticalAlignment: VerticalAlignment.Fill
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
            }

            // ≡ menu
            Container {
                visible: home.menuOpen
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                preferredWidth: 720
                preferredHeight: 720
                background: Color.create("#99000000")
                gestureHandlers: [
                    TapHandler {
                        onTapped: home.menuOpen = false
                    }
                ]
            }
            OxMenu {
                visible: home.menuOpen
                horizontalAlignment: HorizontalAlignment.Left
                verticalAlignment: VerticalAlignment.Top
                items: [
                    { "icon": "asset:///images/onyx/o_library.png", "text": "Thư viện", "key": "library" },
                    { "icon": "asset:///images/onyx/o_playlist.png", "text": "Playlist", "key": "playlists" },
                    { "icon": "asset:///images/onyx/o_eq.png", "text": "Equalizer", "key": "eq" },
                    { "icon": "asset:///images/onyx/o_player.png", "text": "Đang phát", "key": "player" },
                    { "icon": "asset:///images/onyx/o_visual.png", "text": "Visualize", "key": "visual" },
                    { "icon": "asset:///images/onyx/o_queue.png", "text": "Hàng đợi", "key": "queue" },
                    { "icon": "asset:///images/onyx/o_timer.png", "text": "Hẹn giờ tắt", "key": "sleep" },
                    { "icon": "asset:///images/onyx/o_settings.png", "text": "Cài đặt", "key": "settings" }
                ]
                onPicked: {
                    home.menuOpen = false;
                    if (key == "queue") nav.openQueue();
                    else if (key == "sleep") nav.openSleep();
                    else if (key == "playlists") nav.openPlaylists();
                    else if (key == "eq") nav.openEq();
                    else nav.goTab(key);
                }
            }
        }
    }
}
