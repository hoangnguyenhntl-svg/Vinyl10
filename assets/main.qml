import bb.cascades 1.2

NavigationPane {
    id: nav
    peekEnabled: true
    backButtonsVisible: false

    property string currentBg: player.current.bg ? player.current.bg : "asset:///images/bg_default.jpg"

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
            layout: DockLayout {}
            background: Color.create("#1a1214")

            ImageView {
                imageSource: nav.currentBg
                scalingMethod: ScalingMethod.AspectFill
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                background: Color.create("#33000000")
            }

            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill

                // ---- header: logo + name + actions ----
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    topPadding: 14
                    leftPadding: 24
                    rightPadding: 14
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    ImageView {
                        imageSource: "asset:///images/ic_logo.png"
                        preferredWidth: 40
                        preferredHeight: 40
                        verticalAlignment: VerticalAlignment.Center
                    }
                    Label {
                        text: "Vinyl"
                        leftMargin: 12
                        verticalAlignment: VerticalAlignment.Center
                        layoutProperties: StackLayoutProperties {
                            spaceQuota: 1
                        }
                        textStyle.color: Color.White
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 8.5
                        textStyle.fontWeight: FontWeight.Bold
                        textStyle.fontStyle: FontStyle.Italic
                    }
                    ActivityIndicator {
                        running: library.scanning
                        visible: library.scanning
                        preferredWidth: 44
                        preferredHeight: 44
                        verticalAlignment: VerticalAlignment.Center
                    }
                    IconButton {
                        icon: "asset:///images/ic_search.png"
                        size: 64
                        iconSize: 34
                        onClicked: {
                            home.tab = 2;
                            searchField.requestFocus();
                        }
                    }
                    IconButton {
                        icon: "asset:///images/ic_refresh.png"
                        size: 64
                        iconSize: 34
                        onClicked: library.rescan()
                    }
                }

                // ---- tabs ----
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    topPadding: 10
                    bottomPadding: 10
                    leftPadding: 20
                    rightPadding: 20
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    TabPill {
                        label: "Album"
                        selected: home.tab == 0
                        onClicked: home.tab = 0
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    }
                    TabPill {
                        label: "Nghệ sĩ"
                        selected: home.tab == 1
                        onClicked: home.tab = 1
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    }
                    TabPill {
                        label: "Bài hát"
                        selected: home.tab == 2
                        onClicked: home.tab = 2
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    }
                    TabPill {
                        label: "Yêu thích"
                        selected: home.tab == 3
                        onClicked: home.tab = 3
                        layoutProperties: StackLayoutProperties { spaceQuota: 1.2 }
                    }
                }

                // ---- content ----
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    bottomPadding: player.hasCurrent ? 124 : 0
                    leftPadding: 0
                    layoutProperties: StackLayoutProperties {
                        spaceQuota: 1
                    }
                    layout: DockLayout {}

                    // empty state
                    Container {
                        visible: library.trackCount == 0
                        horizontalAlignment: HorizontalAlignment.Center
                        verticalAlignment: VerticalAlignment.Center
                        leftPadding: 50
                        rightPadding: 50
                        ImageView {
                            imageSource: "asset:///images/vinyl.png"
                            preferredWidth: 180
                            preferredHeight: 180
                            opacity: 0.8
                            horizontalAlignment: HorizontalAlignment.Center
                        }
                        Label {
                            text: library.scanning ? "Đang quét nhạc…" : "Chưa có nhạc"
                            horizontalAlignment: HorizontalAlignment.Center
                            textStyle.color: Color.White
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 7
                            textStyle.fontWeight: FontWeight.Bold
                        }
                        Label {
                            visible: !library.scanning
                            text: "Chép nhạc (MP3, FLAC, M4A) vào thư mục Music trên máy hoặc thẻ nhớ, rồi bấm nút làm mới."
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Center
                            textStyle.textAlign: TextAlign.Center
                            textStyle.color: Color.create("#99ffffff")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 5.5
                        }
                    }

                    // ALBUM grid
                    Container {
                    visible: home.tab == 0 && library.trackCount > 0
                    horizontalAlignment: HorizontalAlignment.Fill
                    verticalAlignment: VerticalAlignment.Fill
                    leftPadding: 20
                    rightPadding: 20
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
                            cellAspectRatio: 0.72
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
                                    ImageView {
                                        imageSource: ListItemData.cover ? ListItemData.cover : "asset:///images/nocover.png"
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        preferredHeight: 212
                                        scalingMethod: ScalingMethod.AspectFit
                                    }
                                    Label {
                                        text: ListItemData.title
                                        topMargin: 8
                                        bottomMargin: 0
                                        textStyle.color: Color.White
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 5.8
                                        textStyle.fontWeight: FontWeight.Bold
                                    }
                                    Label {
                                        text: ListItemData.artist
                                        topMargin: 0
                                        textStyle.color: Color.create("#99ffffff")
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
                            leftPadding: 20
                            rightPadding: 20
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
                            text: "Bấm ♥ ở màn hình đang phát để thêm bài yêu thích"
                            multiline: true
                            horizontalAlignment: HorizontalAlignment.Center
                            verticalAlignment: VerticalAlignment.Center
                            textStyle.textAlign: TextAlign.Center
                            textStyle.color: Color.create("#99ffffff")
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

            MiniPlayer {
                onOpenNow: nav.openNowPlaying()
            }
        }
    }
}
