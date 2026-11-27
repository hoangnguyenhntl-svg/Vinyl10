import bb.cascades 1.3

// Two-column album cover grid.
Page {
    id: pg
    property variant nav
    property string tabName: "albums"
    actionBarVisibility: ChromeVisibility.Hidden

    function reload() {
        model.clear();
        model.append(library.albums());
    }
    onCreationCompleted: {
        library.libraryChanged.connect(pg.reload);
        pg.reload();
    }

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
            titleImage: "asset:///images/onyx/h_albums.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 10
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            ListView {
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                dataModel: ArrayDataModel {
                    id: model
                }
                layout: GridListLayout {
                    columnCount: 2
                    cellAspectRatio: 0.86
                    horizontalCellSpacing: 10
                    verticalCellSpacing: 10
                }
                listItemComponents: [
                    ListItemComponent {
                        Container {
                            id: cell
                            horizontalAlignment: HorizontalAlignment.Fill
                            verticalAlignment: VerticalAlignment.Fill
                            background: cell.ListItem.active ? Color.create("#00DDF5") : Color.create("#2E2650")
                            leftPadding: 2
                            rightPadding: 2
                            topPadding: 2
                            bottomPadding: 2
                            Container {
                                horizontalAlignment: HorizontalAlignment.Fill
                                verticalAlignment: VerticalAlignment.Fill
                                background: Color.create("#1C1633")
                                ImageView {
                                    imageSource: ListItemData.cover ? ListItemData.cover : "asset:///images/onyx/o_nocover.png"
                                    horizontalAlignment: HorizontalAlignment.Fill
                                    preferredHeight: 230
                                    scalingMethod: ScalingMethod.AspectFill
                                }
                                Container {
                                    leftPadding: 8
                                    rightPadding: 8
                                    Label {
                                        text: ListItemData.title
                                        bottomMargin: 0
                                        textStyle.color: Color.create("#F5F2FF")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 5.8
                                    }
                                    Label {
                                        text: ListItemData.artist
                                        topMargin: 0
                                        textStyle.color: Color.create("#A79CC0")
                                        textStyle.fontSize: FontSize.PointValue
                                        textStyle.fontSizeValue: 5
                                    }
                                }
                            }
                        }
                    }
                ]
                onTriggered: {
                    var a = dataModel.data(indexPath);
                    pg.nav.openTracks("album", a.key, a.title);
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
