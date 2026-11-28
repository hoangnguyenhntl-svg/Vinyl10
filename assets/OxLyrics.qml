import bb.cascades 1.3

// Lyrics, as scene 9: cover + title/artist, lyric lines with the current line highlighted
// (cyan text on a teal pill) and kept in view, seek bar.
// Source: <song>.lrc next to the audio file (or in a "Lyrics" sub-folder), see src/Lyrics.cpp.
Page {
    id: pg
    property variant nav
    property string tabName: "lyrics"
    property variant lines: []
    property bool synced: false
    property int cur: -1
    property string loadedPath: ""
    property int pos: player.position
    actionBarVisibility: ChromeVisibility.Hidden

    function reload() {
        var path = player.current.path ? player.current.path : "";
        if (path == pg.loadedPath) return;
        pg.loadedPath = path;
        var l = lyrics.load(path);
        pg.lines = l;
        pg.synced = l.length > 0 && l[0].t >= 0;
        pg.cur = -1;
        model.clear();
        model.append(l);
        if (l.length > 0) list.scrollToPosition(ScrollPosition.Beginning, ScrollAnimation.None);
        pg.track();
    }
    // index of the last line whose time has passed (lines are sorted by time)
    function track() {
        if (!pg.synced) return;
        var t = pg.pos + 250;
        var lo = 0, hi = pg.lines.length - 1, idx = -1;
        while (lo <= hi) {
            var mid = Math.floor((lo + hi) / 2);
            if (pg.lines[mid].t <= t) { idx = mid; lo = mid + 1; } else hi = mid - 1;
        }
        if (idx != pg.cur) {
            pg.cur = idx;
            if (idx >= 0) list.scrollToItem([Math.max(0, idx - 2)], ScrollAnimation.Smooth);
        }
    }
    onPosChanged: pg.track()
    onCreationCompleted: {
        player.currentChanged.connect(pg.reload);
        pg.reload();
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

        OxHeader {
            titleText: "Lời bài hát"
            showSearch: false
            onBack: pg.nav.pop()
        }

        // cover + title
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 36
            rightPadding: 24
            topPadding: 4
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: player.current.cover ? player.current.cover : "asset:///images/onyx/o_nocover.png"
                preferredWidth: 110
                preferredHeight: 110
                minWidth: 110
                scalingMethod: ScalingMethod.AspectFit
            }
            Container {
                leftPadding: 22
                verticalAlignment: VerticalAlignment.Center
                layoutProperties: StackLayoutProperties {
                    spaceQuota: 1
                }
                Label {
                    text: player.current.title ? player.current.title : ""
                    bottomMargin: 0
                    textStyle.color: Color.create("#F5F2FF")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 7.5
                    textStyle.fontWeight: FontWeight.Bold
                }
                Label {
                    text: player.current.artist ? player.current.artist : ""
                    topMargin: 0
                    textStyle.color: Color.create("#C9C0E0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6
                }
            }
        }

        // lyric lines
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: 10
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            Label {
                visible: pg.lines.length == 0
                text: player.hasCurrent ? ("Chưa có lời cho bài này.\nChép file \"" + lyrics.hint(player.current.path) + "\" vào cùng thư mục với bài hát (hoặc thư mục con Lyrics) rồi mở lại màn này.") : "Chưa phát bài nào"
                multiline: true
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                maxWidth: 600
                textStyle.textAlign: TextAlign.Center
                textStyle.color: Color.create("#A79CC0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 6
            }
            ListView {
                id: list
                property int cur: pg.cur
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                scrollIndicatorMode: ScrollIndicatorMode.None
                dataModel: ArrayDataModel {
                    id: model
                }
                listItemComponents: [
                    ListItemComponent {
                        Container {
                            id: ln
                            property bool now: ln.ListItem.indexPath[0] == ln.ListItem.view.cur
                            horizontalAlignment: HorizontalAlignment.Fill
                            leftPadding: 40
                            rightPadding: 40
                            topPadding: 4
                            bottomPadding: 4
                            Container {
                                horizontalAlignment: HorizontalAlignment.Center
                                layout: DockLayout {}
                                OxCard {
                                    visible: ln.now
                                    color: "#0E2F3A"
                                    borderColor: "#1B7F8C"
                                    radius: 22
                                }
                                Container {
                                    horizontalAlignment: HorizontalAlignment.Center
                                    verticalAlignment: VerticalAlignment.Center
                                    leftPadding: 26
                                    rightPadding: 26
                                    topPadding: 8
                                    bottomPadding: 8
                                    Label {
                                        text: ListItemData.text != "" ? ListItemData.text : "♪"
                                        multiline: true
                                        horizontalAlignment: HorizontalAlignment.Center
                                        textStyle.textAlign: TextAlign.Center
                                        textStyle.color: Color.create(ln.now ? "#22E5F2" : "#E6DFFF")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: ln.now ? 8 : 7
                                        textStyle.fontWeight: ln.now ? FontWeight.Bold : FontWeight.Normal
                                    }
                                }
                            }
                        }
                    }
                ]
                onTriggered: {
                    // tap a synced line = jump there
                    var d = model.data(indexPath);
                    if (d.t >= 0 && player.duration > 0) player.seekFraction(d.t / player.duration);
                }
            }
        }

        OxSeek {
            topMargin: 6
            leftPadding: 40
            rightPadding: 40
            bottomPadding: 10
        }
    }
}
