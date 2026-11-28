import bb.cascades 1.3

// Settings, as scene 10: list cards with icon box, title, subtitle and chevron.
// Equalizer and the sleep timer open their dialogs / pages from here.
Page {
    id: pg
    property variant nav
    property string tabName: "settings"
    property bool saver: player.setting("saver", false) == true || player.setting("saver", false) == "true"
    property bool showKeys: false
    property bool lockOn: !(player.setting("lockscreen", true) == false || player.setting("lockscreen", true) == "false")
    actionBarVisibility: ChromeVisibility.Hidden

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
            titleText: "Cài đặt"
            showSearch: false
            onBack: pg.nav.pop()
        }

        ScrollView {
            horizontalAlignment: HorizontalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 20
                rightPadding: 20
                topPadding: 8
                bottomPadding: 14

                OxListCard {
                    icon: "asset:///images/onyx/o_palette.png"
                    text: "Giao diện"
                    subtitle: "Tối (Dark)"
                    chevron: true
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_visual.png"
                    text: "Hiệu ứng visualizer"
                    subtitle: "Spectrum Bars · Mirror Bars · Circle · Particles"
                    chevron: true
                    onClicked: pg.nav.goTab("visual")
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_eq.png"
                    text: "Equalizer"
                    subtitle: player.eqNames[player.eqPreset]
                    chevron: true
                    onClicked: pg.nav.openEq()
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_keyboard.png"
                    text: "Phím tắt"
                    subtitle: "Phím của BlackBerry Classic"
                    chevron: true
                    selected: pg.showKeys
                    onClicked: pg.showKeys = !pg.showKeys
                }
                Container {
                    visible: pg.showKeys
                    horizontalAlignment: HorizontalAlignment.Fill
                    leftPadding: 22
                    rightPadding: 14
                    topPadding: 8
                    bottomPadding: 4
                    Label {
                        multiline: true
                        text: "Space: phát / tạm dừng\nS: trộn bài\nR: lặp lại\nV: Visualize\nN / B: bài tiếp / bài trước (màn Đang phát, Visualize)\nGiữ lâu một bài: phát tiếp theo, thêm hàng đợi, yêu thích\nTrackpad: lướt để chọn nút, nhấn trackpad để bấm\nKhi khoá máy: bấm phím âm lượng để hiện nút ⏮ ⏯ ⏭"
                        textStyle.color: Color.create("#E6DFFF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 5.5
                    }
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_storage.png"
                    text: "Bộ nhớ"
                    subtitle: library.scanning ? "Đang quét nhạc…" : (library.trackCount + " bài · " + library.folderCount + " thư mục · chạm để quét lại")
                    chevron: true
                    active: !library.scanning
                    onClicked: library.rescan()
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_player.png"
                    text: "Hiện trên màn hình khoá"
                    subtitle: (pg.lockOn ? "BẬT" : "TẮT") + " · mục Đang phát trong Hub (áp dụng từ bài kế tiếp)"
                    chevron: true
                    selected: pg.lockOn
                    onClicked: {
                        pg.lockOn = !pg.lockOn;
                        player.setSetting("lockscreen", pg.lockOn);
                    }
                }                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_more.png"
                    text: "Khác"
                    subtitle: "Tiết kiệm pin (visualizer chậm hơn): " + (pg.saver ? "BẬT" : "TẮT")
                    chevron: true
                    selected: pg.saver
                    onClicked: {
                        pg.saver = !pg.saver;
                        player.setSetting("saver", pg.saver);
                    }
                }
                OxListCard {
                    topMargin: 8
                    icon: "asset:///images/onyx/o_timer.png"
                    text: "Hẹn giờ tắt"
                    subtitle: player.sleepMode == 0 ? "Tắt · chạm để hẹn giờ dừng nhạc" : ("Còn " + player.sleepText)
                    chevron: true
                    selected: player.sleepMode != 0
                    onClicked: pg.nav.openSleep()
                }

                Label {
                    topMargin: 16
                    text: "Giới thiệu"
                    textStyle.color: Color.create("#C084FC")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.5
                    textStyle.fontWeight: FontWeight.Bold
                }
                Label {
                    multiline: true
                    text: "ONYX Music – trình phát nhạc offline cho BlackBerry Q20\n" + library.trackCount + " bài · " + library.albumCount + " album · " + library.artistCount + " nghệ sĩ · " + library.folderCount + " thư mục\nPhổ âm thật cho MP3 / FLAC (minimp3, dr_flac)"
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.2
                }
            }
        }
    }
}
