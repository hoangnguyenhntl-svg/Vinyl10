import bb.cascades 1.3

// Settings: scan, visualizer, power saver, queue, shortcuts, about.
// EQ and sleep timer belong to later milestones and show a disabled state.
Page {
    id: pg
    property variant nav
    property string tabName: "settings"
    property bool saver: player.setting("saver", false) == true || player.setting("saver", false) == "true"
    property bool showKeys: false
    actionBarVisibility: ChromeVisibility.Hidden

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
            titleImage: "asset:///images/onyx/h_settings.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        ScrollView {
            horizontalAlignment: HorizontalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                bottomPadding: 10

                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxButton {
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_refresh.png"
                        text: library.scanning ? "Đang quét…" : "Quét nhạc"
                        active: !library.scanning
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: library.rescan()
                    }
                    OxButton {
                        leftMargin: 8
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_visual.png"
                        text: "Visualizer"
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.nav.goTab("visual")
                    }
                }
                Container {
                    topMargin: 8
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxButton {
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_eq.png"
                        text: "Equalizer"
                        note: "sắp có"
                        active: false
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    }
                    OxButton {
                        leftMargin: 8
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_timer.png"
                        text: "Hẹn giờ tắt"
                        note: "sắp có"
                        active: false
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                    }
                }
                Container {
                    topMargin: 8
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxButton {
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_queue.png"
                        text: "Hàng đợi"
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.nav.openQueue()
                    }
                    OxButton {
                        leftMargin: 8
                        center: false
                        iconSize: 28
                        icon: "asset:///images/onyx/os_keyboard.png"
                        text: "Phím tắt"
                        selected: pg.showKeys
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.showKeys = !pg.showKeys
                    }
                }
                OxButton {
                    topMargin: 8
                    center: false
                    iconSize: 28
                    icon: "asset:///images/onyx/os_storage.png"
                    text: "Tiết kiệm pin (visualizer chậm hơn)"
                    note: pg.saver ? "BẬT" : "TẮT"
                    selected: pg.saver
                    onClicked: {
                        pg.saver = !pg.saver;
                        player.setSetting("saver", pg.saver);
                    }
                }

                // keyboard shortcuts
                Container {
                    visible: pg.showKeys
                    topMargin: 12
                    horizontalAlignment: HorizontalAlignment.Fill
                    background: Color.create("#2E2650")
                    leftPadding: 2
                    rightPadding: 2
                    topPadding: 2
                    bottomPadding: 2
                    Container {
                        horizontalAlignment: HorizontalAlignment.Fill
                        background: Color.create("#1C1633")
                        leftPadding: 14
                        rightPadding: 14
                        topPadding: 10
                        bottomPadding: 10
                        Label {
                            text: "Phím tắt"
                            textStyle.color: Color.create("#C084FC")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 6.5
                            textStyle.fontWeight: FontWeight.Bold
                        }
                        Label {
                            multiline: true
                            text: "Space: phát / tạm dừng\nS: trộn bài\nR: lặp lại\nV: visualizer\nN / B: bài tiếp / bài trước (màn Now Playing, Visualizer)\nGiữ lâu một bài: phát tiếp theo, thêm hàng đợi, yêu thích"
                            textStyle.color: Color.create("#F5F2FF")
                            textStyle.fontSize: FontSize.PointValue
                            textStyle.fontSizeValue: 5.5
                        }
                    }
                }

                // about
                Container {
                    topMargin: 16
                    Label {
                        text: "Giới thiệu"
                        textStyle.color: Color.create("#C084FC")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 6.5
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    Label {
                        multiline: true
                        text: "Trình phát nhạc offline cho BlackBerry Q20 · không cần mạng\n" + library.trackCount + " bài · " + library.albumCount + " album · " + library.artistCount + " nghệ sĩ · " + library.folderCount + " thư mục\nPhổ âm thật cho MP3 / FLAC (minimp3, dr_flac)"
                        textStyle.color: Color.create("#A79CC0")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.2
                    }
                }
            }
        }

        OxMini {
            onOpenNow: pg.nav.openNowPlaying()
        }
        OxNav {
            current: "settings"
            onTab: pg.nav.goTab(name)
        }
    }
}
