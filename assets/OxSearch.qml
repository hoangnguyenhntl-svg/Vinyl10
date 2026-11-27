import bb.cascades 1.3

// Local search over titles / artists / albums (accent-insensitive, done in Library::tracks()).
Page {
    id: pg
    property variant nav
    property string tabName: "search"
    property variant results: []
    property int count: 0
    actionBarVisibility: ChromeVisibility.Hidden

    function run(q) {
        var list = q.length == 0 ? [] : library.tracks(q);
        if (list.length > 200) list = list.slice(0, 200);
        pg.results = list;
        pg.count = list.length;
        model.clear();
        model.append(list);
    }
    onCreationCompleted: field.requestFocus()

    Container {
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
            titleImage: "asset:///images/onyx/h_search.png"
            showSearch: false
            onBack: pg.nav.pop()
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 10
            bottomPadding: 8
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                background: Color.create("#A855F7")
                leftPadding: 2
                rightPadding: 2
                topPadding: 2
                bottomPadding: 2
                TextField {
                    id: field
                    hintText: "Tên bài hát, nghệ sĩ, album…"
                    clearButtonVisible: true
                    onTextChanging: pg.run(text)
                }
            }
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            Label {
                visible: pg.count == 0 && field.text.length > 0
                text: "Không tìm thấy"
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Top
                textStyle.color: Color.create("#A79CC0")
            }
            ListView {
                property string currentPath: player.current.path ? player.current.path : ""
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                dataModel: ArrayDataModel {
                    id: model
                }
                listItemComponents: [
                    ListItemComponent {
                        OxRow {
                            id: sr
                            title: ListItemData.title
                            subtitle: ListItemData.artist + (ListItemData.album ? " · " + ListItemData.album : "")
                            thumb: ListItemData.thumb ? ListItemData.thumb : ""
                            current: ListItemData.path == sr.ListItem.view.currentPath
                            pressed: sr.ListItem.active
                        }
                    }
                ]
                onTriggered: player.playTracks(pg.results, indexPath[0])
            }
        }

        OxMini {
            onOpenNow: pg.nav.openNowPlaying()
        }
        OxNav {
            current: ""
            onTab: pg.nav.goTab(name)
        }
    }
}
