import bb.cascades 1.3

// Queue: tap to play, long-press to remove; "clear" keeps the current track.
Page {
    id: pg
    property variant nav
    property string tabName: "queue"
    property int count: 0
    actionBarVisibility: ChromeVisibility.Hidden

    function reload() {
        var q = player.queue;
        var list = [];
        for (var i = 0; i < q.length; ++i) {
            var t = q[i];
            t.qi = i;
            list.push(t);
        }
        model.clear();
        model.append(list);
        pg.count = list.length;
    }
    onCreationCompleted: {
        player.queueChanged.connect(pg.reload);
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
            titleImage: "asset:///images/onyx/h_queue.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            leftPadding: 16
            rightPadding: 16
            topPadding: 10
            bottomPadding: 8
            OxButton {
                small: true
                iconSize: 24
                icon: "asset:///images/onyx/os_queue.png"
                text: "Xoá hàng đợi (giữ bài đang phát)"
                active: pg.count > 1
                onClicked: player.clearQueue()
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
                visible: pg.count == 0
                text: "Hàng đợi trống"
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#A79CC0")
            }
            ListView {
                property int currentIndex: player.queueIndex
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                dataModel: ArrayDataModel {
                    id: model
                }
                listItemComponents: [
                    ListItemComponent {
                        OxRow {
                            id: qr
                            title: ListItemData.title
                            subtitle: ListItemData.artist
                            thumb: ListItemData.thumb ? ListItemData.thumb : ""
                            rightText: ListItemData.durationText
                            current: ListItemData.qi == qr.ListItem.view.currentIndex
                            pressed: qr.ListItem.active
                            contextActions: [
                                ActionSet {
                                    title: ListItemData.title
                                    ActionItem {
                                        title: "Xoá khỏi hàng đợi"
                                        onTriggered: player.removeFromQueue(ListItemData.qi)
                                    }
                                }
                            ]
                        }
                    }
                ]
                onTriggered: player.playAt(dataModel.data(indexPath).qi)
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
