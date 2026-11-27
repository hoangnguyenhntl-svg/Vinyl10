import bb.cascades 1.2

NavigationPane {
    id: nav
    peekEnabled: true
    backButtonsVisible: false

    function openAlbum(key) {
        var p = listPageDef.createObject();
        p.navPane = nav;
        p.loadAlbum(key);
        nav.push(p);
    }
    function openArtist(name) {
        var p = listPageDef.createObject();
        p.navPane = nav;
        p.loadArtist(name);
        nav.push(p);
    }
    function openNowPlaying() {
        if (!player.hasCurrent) return;
        var p = nowDef.createObject();
        p.navPane = nav;
        nav.push(p);
    }

    onPopTransitionEnded: page.destroy()

    attachedObjects: [
        ComponentDefinition {
            id: listPageDef
            source: "ListPage.qml"
        },
        ComponentDefinition {
            id: nowDef
            source: "NowPlaying.qml"
        }
    ]

    Page {
        id: home
        property int tab: 0
        property int favCount: 0
        actionBarVisibility: ChromeVisibility.Hidden

        function reload() {
            albumModel.clear();
            albumModel.append(library.albums());
            artistModel.clear();
            artistModel.append(library.artists());
            reloadSongs();
            reloadFavs();
        }
        function reloadSongs() {
            songModel.clear();
            songModel.append(library.tracks(searchField.text));
        }
        function reloadFavs() {
            favModel.clear();
            favModel.append(library.tracksByPaths(player.favorites));
            home.favCount = favModel.size();
        }
        function listOf(model) {
            var out = [];
            for (var i = 0; i < model.size(); ++i) out.push(model.value(i));
            return out;
        }

        onCreationCompleted: {
            library.libraryChanged.connect(home.reload);
            player.favoritesChanged.connect(home.reloadFavs);
            home.reload();
        }

        shortcuts: [
            Shortcut {
                key: "P"
                onTriggered: player.toggle()
            },
            Shortcut {
                key: "N"
                onTriggered: player.next()
            },
            Shortcut {
                key: "B"
                onTriggered: player.previous()
            }
        ]

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: gridPaint.imagePaint
            attachedObjects: [
                ImagePaintDefinition {
                    id: gridPaint
                    imageSource: "asset:///images/px/grid.png"
                    repeatPattern: RepeatPattern.XY
                }
            ]

            // ---- NGÀY / ♥ VINYL ♥ / GIỜ ----
            PxHeader {
            }

            // ---- library counters + search / refresh ----
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topPadding: 6
                leftPadding: 20
                rightPadding: 14
                layout: StackLayout {
                    orientation: LayoutOrientation.LeftToRight
                }
                ImageView {
                    imageSource: "asset:///images/px/s_album.png"
                    verticalAlignment: VerticalAlignment.Center
                }
                PxNumber {
                    prefix: "n"
                    text: "" + library.albumCount
                    leftMargin: 8
                    verticalAlignment: VerticalAlignment.Center
                }
                ImageView {
                    imageSource: "asset:///images/px/s_artist.png"
                    leftMargin: 22
                    verticalAlignment: VerticalAlignment.Center
                }
                PxNumber {
                    prefix: "n"
                    text: "" + library.artistCount
                    leftMargin: 8
                    verticalAlignment: VerticalAlignment.Center
                }
                ImageView {
                    imageSource: "asset:///images/px/s_song.png"
                    leftMargin: 22
                    verticalAlignment: VerticalAlignment.Center
                }
                PxNumber {
                    prefix: "n"
                    text: "" + library.trackCount
                    leftMargin: 8
                    verticalAlignment: VerticalAlignment.Center
                }
                Container {
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                }
                ActivityIndicator {
                    running: library.scanning
                    visible: library.scanning
                    preferredWidth: 48
                    preferredHeight: 48
                    verticalAlignment: VerticalAlignment.Center
                }
                IconButton {
                    icon: "asset:///images/px/g_search.png"
                    bgImage: "asset:///images/px/btn.amd"
                    size: 62
                    iconSize: 44
                    leftMargin: 8
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: {
                        home.tab = 2;
                        searchField.requestFocus();
                    }
                }
                IconButton {
                    icon: "asset:///images/px/g_refresh.png"
                    bgImage: "asset:///images/px/btn.amd"
                    size: 62
                    iconSize: 44
                    leftMargin: 8
                    verticalAlignment: VerticalAlignment.Center
                    onClicked: library.rescan()
                }
            }

            // ---- content panel ----
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topPadding: 8
                leftPadding: 14
                rightPadding: 14
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                layout: DockLayout {}

                ImageView {
                    imageSource: "asset:///images/px/panel.amd"
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                }

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    topPadding: 10
                    bottomPadding: 10
                    leftPadding: 4
                    rightPadding: 4
                    layout: DockLayout {}

                    // empty state
                    Container {
                        visible: library.trackCount == 0
                        horizontalAlignment: HorizontalAlignment.Center
                        verticalAlignment: VerticalAlignment.Center
                        leftPadding: 40
                        rightPadding: 40
                        ImageView {
                            imageSource: "asset:///images/px/vinyl.png"
                            preferredWidth: 168
                            preferredHeight: 168
                            horizontalAlignment: HorizontalAlignment.Center
                        }
                        ImageView {
                            imageSource: library.scanning ? "asset:///images/px/lbl_scan.png" : "asset:///images/px/lbl_empty.png"
                            topMargin: 14
                            horizontalAlignment: HorizontalAlignment.Center
                        }
                        Label {
                            visible: !library.scanning
                            text: "Chép nhạc (MP3, FLAC, M4A) vào thư mục Music trên máy hoặc thẻ nhớ, rồi bấm nút làm mới."
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Center
                            textStyle.textAlign: TextAlign.Center
                            textStyle.color: Color.create("#7A6C93")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 5.5
                        }
                    }

                    // ALBUM grid
                    Container {
                        visible: home.tab == 0 && library.trackCount > 0
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        leftPadding: 14
                        rightPadding: 14
                        ListView {
                            id: albumList
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Fill
                            scrollIndicatorMode: ScrollIndicatorMode.None
                            dataModel: ArrayDataModel {
                                id: albumModel
                            }
                            layout: GridListLayout {
                                columnCount: 3
                                cellAspectRatio: 0.74
                                horizontalCellSpacing: 16
                                verticalCellSpacing: 12
                            }
                            function itemType(data, indexPath) {
                                return "item";
                            }
                            listItemComponents: [
                                ListItemComponent {
                                    type: "item"
                                    Container {
                                        id: cell
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        verticalAlignment: VerticalAlignment.Fill
                                        opacity: cell.ListItem.active ? 0.6 : 1.0
                                        Container {
                                            horizontalAlignment: HorizontalAlignment.Fill
                                            background: Color.create("#5E4E74")
                                            leftPadding: 4
                                            rightPadding: 4
                                            topPadding: 4
                                            bottomPadding: 4
                                            ImageView {
                                                imageSource: ListItemData.cover ? ListItemData.cover : "asset:///images/px/nocover.png"
                                                horizontalAlignment: HorizontalAlignment.Fill
                                                preferredHeight: 190
                                                scalingMethod: ScalingMethod.AspectFill
                                            }
                                        }
                                        Label {
                                            text: ListItemData.title
                                            topMargin: 6
                                            bottomMargin: 0
                                            textStyle.color: Color.create("#3B2E52")
                                            textStyle.fontSize: FontSize.PointValue
                                            textStyle.fontSizeValue: 5.8
                                            textStyle.fontWeight: FontWeight.Bold
                                        }
                                        Label {
                                            text: ListItemData.artist
                                            topMargin: 0
                                            textStyle.color: Color.create("#7A6C93")
                                            textStyle.fontSize: FontSize.PointValue
                                            textStyle.fontSizeValue: 5
                                        }
                                    }
                                }
                            ]
                            onTriggered: {
                                var a = dataModel.data(indexPath);
                                nav.openAlbum(a.key);
                            }
                        }
                    }

                    // ARTISTS
                    ListView {
                        visible: home.tab == 1 && library.trackCount > 0
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        scrollIndicatorMode: ScrollIndicatorMode.None
                        dataModel: ArrayDataModel {
                            id: artistModel
                        }
                        function itemType(data, indexPath) {
                            return "item";
                        }
                        listItemComponents: [
                            ListItemComponent {
                                type: "item"
                                TrackRow {
                                    id: ar
                                    title: ListItemData.name
                                    subtitle: ListItemData.meta
                                    thumb: ListItemData.thumb ? ListItemData.thumb : ""
                                    pressed: ar.ListItem.active
                                }
                            }
                        ]
                        onTriggered: {
                            var a = dataModel.data(indexPath);
                            nav.openArtist(a.name);
                        }
                    }

                    // SONGS (+ search)
                    Container {
                        visible: home.tab == 2 && library.trackCount > 0
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        Container {
                            leftPadding: 16
                            rightPadding: 16
                            bottomPadding: 6
                            TextField {
                                id: searchField
                                hintText: "Tìm bài hát, nghệ sĩ, album"
                                clearButtonVisible: true
                                onTextChanging: home.reloadSongs()
                            }
                        }
                        ListView {
                            id: songList
                            property string currentPath: player.current.path ? player.current.path : ""
                            horizontalAlignment: HorizontalAlignment.Fill
                            scrollIndicatorMode: ScrollIndicatorMode.None
                            dataModel: ArrayDataModel {
                                id: songModel
                            }
                            function itemType(data, indexPath) {
                                return "item";
                            }
                            listItemComponents: [
                                ListItemComponent {
                                    type: "item"
                                    TrackRow {
                                        id: sr
                                        title: ListItemData.title
                                        subtitle: ListItemData.artist
                                        rightText: ListItemData.durationText
                                        thumb: ListItemData.thumb ? ListItemData.thumb : ""
                                        current: ListItemData.path == sr.ListItem.view.currentPath
                                        pressed: sr.ListItem.active
                                    }
                                }
                            ]
                            onTriggered: {
                                player.playTracks(home.listOf(songModel), indexPath[0]);
                            }
                        }
                    }

                    // FAVORITES
                    Container {
                        visible: home.tab == 3 && library.trackCount > 0
                        horizontalAlignment: HorizontalAlignment.Fill
                        verticalAlignment: VerticalAlignment.Fill
                        layout: DockLayout {}
                        Label {
                            visible: home.favCount == 0
                            text: "Bấm ♥ THÍCH ở màn hình đang phát để thêm bài yêu thích"
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Center
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.textAlign: TextAlign.Center
                            textStyle.color: Color.create("#7A6C93")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 5.5
                        }
                        ListView {
                            id: favList
                            property string currentPath: player.current.path ? player.current.path : ""
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Fill
                            scrollIndicatorMode: ScrollIndicatorMode.None
                            dataModel: ArrayDataModel {
                                id: favModel
                            }
                            function itemType(data, indexPath) {
                                return "item";
                            }
                            listItemComponents: [
                                ListItemComponent {
                                    type: "item"
                                    TrackRow {
                                        id: fr
                                        title: ListItemData.title
                                        subtitle: ListItemData.artist
                                        rightText: ListItemData.durationText
                                        thumb: ListItemData.thumb ? ListItemData.thumb : ""
                                        current: ListItemData.path == fr.ListItem.view.currentPath
                                        pressed: fr.ListItem.active
                                    }
                                }
                            ]
                            onTriggered: {
                                player.playTracks(home.listOf(favModel), indexPath[0]);
                            }
                        }
                    }
                }
            }

            // ---- now playing pill ----
            MiniPlayer {
                onOpenNow: nav.openNowPlaying()
            }

            // ---- bottom tile strip ----
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                topMargin: 0
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 3
                    background: Color.create("#5E4E74")
                }
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create("#CDB9E0")
                    topPadding: 10
                    bottomPadding: 10
                    leftPadding: 10
                    rightPadding: 10
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    PxTile {
                        icon: "asset:///images/px/g_album.png"
                        label: "asset:///images/px/t_album.png"
                        selected: home.tab == 0
                        onClicked: home.tab = 0
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                    PxTile {
                        icon: "asset:///images/px/g_artist.png"
                        label: "asset:///images/px/t_artist.png"
                        selected: home.tab == 1
                        onClicked: home.tab = 1
                        leftMargin: 6
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                    PxTile {
                        icon: "asset:///images/px/g_song.png"
                        label: "asset:///images/px/t_song.png"
                        selected: home.tab == 2
                        onClicked: home.tab = 2
                        leftMargin: 6
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                    PxTile {
                        icon: "asset:///images/px/g_heart_on.png"
                        label: "asset:///images/px/t_fav.png"
                        selected: home.tab == 3
                        onClicked: home.tab = 3
                        leftMargin: 6
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                    PxTile {
                        icon: "asset:///images/px/g_now.png"
                        label: "asset:///images/px/t_now.png"
                        opacity: player.hasCurrent ? 1.0 : 0.45
                        onClicked: nav.openNowPlaying()
                        leftMargin: 6
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                    }
                }
            }
        }
    }
}
