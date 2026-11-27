import bb.cascades 1.3

// Artists or folders list -> drill down to OxTracks.
Page {
    id: pg
    property variant nav
    property string tabName: "groups"
    property string mode: "artist"
    property int count: 0
    actionBarVisibility: ChromeVisibility.Hidden

    function load(m) {
        pg.mode = m;
        reload();
    }
    function reload() {
        var list = pg.mode == "folder" ? library.folders() : library.artists();
        model.clear();
        model.append(list);
        pg.count = list.length;
    }
    onCreationCompleted: library.libraryChanged.connect(pg.reload)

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
            titleImage: pg.mode == "folder" ? "asset:///images/onyx/h_folders.png" : "asset:///images/onyx/h_artists.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            topPadding: 10
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            layout: DockLayout {}
            Label {
                visible: pg.count == 0
                text: "Không có mục nào"
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#A79CC0")
            }
            ListView {
                property bool folders: pg.mode == "folder"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                dataModel: ArrayDataModel {
                    id: model
                }
                listItemComponents: [
                    ListItemComponent {
                        OxRow {
                            id: gr
                            title: ListItemData.name
                            subtitle: ListItemData.meta
                            thumb: ListItemData.thumb ? ListItemData.thumb : ""
                            icon: ListItemData.thumb ? "" : (gr.ListItem.view.folders ? "asset:///images/onyx/o_folder.png" : "asset:///images/onyx/o_artist.png")
                            rightText: ""
                            pressed: gr.ListItem.active
                        }
                    }
                ]
                onTriggered: {
                    var g = dataModel.data(indexPath);
                    if (pg.mode == "folder") pg.nav.openTracks("folder", g.path, g.name);
                    else pg.nav.openTracks("artist", g.name, g.name);
                }
            }
        }

        OxMini {
            onOpenNow: pg.nav.openNowPlaying()
        }
        OxNav {
            current: "library"
            onTab: pg.nav.goTab(name)
        }
    }
}
