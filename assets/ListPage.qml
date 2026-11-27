import bb.cascades 1.2

// Album / artist detail page, modelled on the reference: cover + peeking vinyl, big title,
// Play / Shuffle buttons, track list inside a rounded translucent panel.
Page {
    id: page
    property variant navPane
    property variant info: ({})
    property variant tracks: []
    property string kindLabel: "ALBUM"
    property bool numbered: true

    actionBarVisibility: ChromeVisibility.Hidden

    function loadAlbum(key) {
        kindLabel = "ALBUM";
        numbered = true;
        info = library.album(key);
        tracks = library.albumTracks(key);
        fill();
    }
    function loadArtist(name) {
        var a = library.artist(name);
        var list = library.artistTracks(name);
        kindLabel = "NGHỆ SĨ";
        numbered = false;
        info = {
            "title": a.name,
            "artist": "",
            "meta": list.length + " bài",
            "format": "",
            "cover": a.cover,
            "bg": a.bg
        };
        tracks = list;
        fill();
    }
    function fill() {
        model.clear();
        var h = {
            "kind": "header",
            "kindLabel": kindLabel,
            "title": info.title,
            "artist": info.artist ? info.artist : "",
            "meta": info.meta ? info.meta : "",
            "format": info.format ? info.format : "",
            "cover": info.cover ? info.cover : ""
        };
        model.append(h);
        var n = tracks.length;
        for (var i = 0; i < n; ++i) {
            var t = tracks[i];
            t.kind = "track";
            t.index = i;
            t.num = (numbered && t.trackNo > 0) ? ("" + t.trackNo) : ("" + (i + 1));
            t.pos = n == 1 ? "single" : (i == 0 ? "top" : (i == n - 1 ? "bot" : "mid"));
            model.append(t);
        }
        model.append({ "kind": "spacer" });
    }

    Container {
        layout: DockLayout {}
        background: Color.create("#1a1214")

        ImageView {
            imageSource: page.info.bg ? page.info.bg : "asset:///images/bg_default.jpg"
            scalingMethod: ScalingMethod.AspectFill
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            background: Color.create("#26000000")
        }

        ListView {
            id: list
            property string currentPath: player.current.path ? player.current.path : ""
            property bool numbered: page.numbered
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            scrollIndicatorMode: ScrollIndicatorMode.None
            dataModel: ArrayDataModel {
                id: model
            }
            function itemType(data, indexPath) {
                return data.kind;
            }
            function playAll() {
                player.playTracks(page.tracks, 0);
            }
            function shuffleAll() {
                player.shuffleTracks(page.tracks);
            }

            listItemComponents: [
                ListItemComponent {
                    type: "header"
                    Container {
                        id: hdr
                        horizontalAlignment: HorizontalAlignment.Fill
                        topPadding: 92
                        leftPadding: 24
                        rightPadding: 20
                        bottomPadding: 26

                        Container {
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            // cover with vinyl peeking out on the right
                            Container {
                                preferredWidth: 300
                                minWidth: 300
                                preferredHeight: 236
                                layout: DockLayout {}
                                ImageView {
                                    imageSource: "asset:///images/vinyl.png"
                                    preferredWidth: 220
                                    preferredHeight: 220
                                    translationX: 74
                                    verticalAlignment: VerticalAlignment.Center
                                }
                                ImageView {
                                    imageSource: "asset:///images/shadow.amd"
                                    preferredWidth: 270
                                    preferredHeight: 270
                                    translationX: -17
                                    translationY: -10
                                    verticalAlignment: VerticalAlignment.Center
                                }
                                ImageView {
                                    imageSource: ListItemData.cover != "" ? ListItemData.cover : "asset:///images/nocover.png"
                                    preferredWidth: 236
                                    preferredHeight: 236
                                    verticalAlignment: VerticalAlignment.Center
                                }
                            }
                            Container {
                                leftPadding: 14
                                verticalAlignment: VerticalAlignment.Center
                                layoutProperties: StackLayoutProperties {
                                    spaceQuota: 1
                                }
                                Label {
                                    text: ListItemData.kindLabel
                                    bottomMargin: 0
                                    textStyle.color: Color.create("#80ffffff")
                                    textStyle.fontSize: FontSize.PointValue
                                    textStyle.fontSizeValue: 4.5
                                    textStyle.fontWeight: FontWeight.Bold
                                }
                                Label {
                                    text: ListItemData.title
                                    multiline: true
                                    autoSize.maxLineCount: 2
                                    topMargin: 0
                                    bottomMargin: 0
                                    textStyle.color: Color.White
                                    textStyle.fontSize: FontSize.PointValue
                                    textStyle.fontSizeValue: ListItemData.title.length > 14 ? 9 : 12
                                    textStyle.fontWeight: FontWeight.Bold
                                }
                                Label {
                                    visible: ListItemData.artist != ""
                                    text: ListItemData.artist
                                    topMargin: 2
                                    bottomMargin: 0
                                    textStyle.color: Color.create("#f2ffffff")
                                    textStyle.fontSize: FontSize.PointValue
                                    textStyle.fontSizeValue: 6.5
                                    textStyle.fontWeight: FontWeight.Bold
                                }
                                Label {
                                    text: ListItemData.meta
                                    topMargin: 4
                                    multiline: true
                                    textStyle.color: Color.create("#99ffffff")
                                    textStyle.fontSize: FontSize.PointValue
                                    textStyle.fontSizeValue: 5
                                }
                                Container {
                                    visible: ListItemData.format != ""
                                    topMargin: 4
                                    layout: DockLayout {}
                                    ImageView {
                                        imageSource: "asset:///images/pill_glass.amd"
                                        horizontalAlignment: HorizontalAlignment.Fill
                                        verticalAlignment: VerticalAlignment.Fill
                                    }
                                    Container {
                                    leftPadding: 16
                                    rightPadding: 16
                                    topPadding: 4
                                    bottomPadding: 4
                                    Label {
                                        text: ListItemData.format
                                        textStyle.color: Color.White
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 4.5
                                        textStyle.fontWeight: FontWeight.Bold
                                    }
                                    }
                                }
                            }
                        }

                        // Play / Shuffle
                        Container {
                            topPadding: 28
                            layout: StackLayout {
                                orientation: LayoutOrientation.LeftToRight
                            }
                            Container {
                                preferredHeight: 72
                                preferredWidth: 200
                                layout: DockLayout {}
                                ImageView {
                                    imageSource: "asset:///images/pill_white.amd"
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    verticalAlignment: VerticalAlignment.Fill
                                }
                                Container {
                                    horizontalAlignment: HorizontalAlignment.Center
                                    verticalAlignment: VerticalAlignment.Center
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    ImageView {
                                        imageSource: "asset:///images/ic_play_dark.png"
                                        preferredWidth: 34
                                        preferredHeight: 34
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                    Label {
                                        text: "Phát"
                                        verticalAlignment: VerticalAlignment.Center
                                        textStyle.color: Color.create("#140e0f")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 6.5
                                        textStyle.fontWeight: FontWeight.Bold
                                    }
                                }
                                onTouch: {
                                    if (event.isDown()) opacity = 0.7
                                    else if (event.isUp() || event.isCancel()) opacity = 1.0
                                }
                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: hdr.ListItem.view.playAll()
                                    }
                                ]
                            }
                            Container {
                                leftMargin: 16
                                preferredHeight: 72
                                preferredWidth: 230
                                layout: DockLayout {}
                                ImageView {
                                    imageSource: "asset:///images/pill_glass.amd"
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    verticalAlignment: VerticalAlignment.Fill
                                }
                                Container {
                                    horizontalAlignment: HorizontalAlignment.Center
                                    verticalAlignment: VerticalAlignment.Center
                                    layout: StackLayout {
                                        orientation: LayoutOrientation.LeftToRight
                                    }
                                    ImageView {
                                        imageSource: "asset:///images/ic_shuffle.png"
                                        preferredWidth: 32
                                        preferredHeight: 32
                                        verticalAlignment: VerticalAlignment.Center
                                    }
                                    Label {
                                        text: "Trộn bài"
                                        verticalAlignment: VerticalAlignment.Center
                                        textStyle.color: Color.White
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 6.5
                                        textStyle.fontWeight: FontWeight.Bold
                                    }
                                }
                                onTouch: {
                                    if (event.isDown()) opacity = 0.7
                                    else if (event.isUp() || event.isCancel()) opacity = 1.0
                                }
                                gestureHandlers: [
                                    TapHandler {
                                        onTapped: hdr.ListItem.view.shuffleAll()
                                    }
                                ]
                            }
                        }
                    }
                },
                ListItemComponent {
                    type: "track"
                    TrackRow {
                        id: tr
                        pos: ListItemData.pos
                        title: ListItemData.title
                        subtitle: tr.ListItem.view.numbered ? "" : ListItemData.album
                        rightText: ListItemData.durationText
                        thumb: ListItemData.thumb ? ListItemData.thumb : ""
                        number: ListItemData.num
                        showThumb: !tr.ListItem.view.numbered
                        current: ListItemData.path == tr.ListItem.view.currentPath
                        pressed: tr.ListItem.active
                    }
                },
                ListItemComponent {
                    type: "spacer"
                    Container {
                        preferredHeight: 150
                    }
                }
            ]

            onTriggered: {
                var d = dataModel.data(indexPath);
                if (d.kind == "track") player.playTracks(page.tracks, d.index);
            }
        }

        // floating back button
        Container {
            topPadding: 16
            leftPadding: 16
            IconButton {
                icon: "asset:///images/ic_back.png"
                bgImage: "asset:///images/circle_glass.png"
                size: 64
                iconSize: 34
                onClicked: page.navPane.pop()
            }
        }

        MiniPlayer {
            onOpenNow: page.navPane.openNowPlaying()
        }
    }
}
