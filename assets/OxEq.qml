import bb.cascades 1.4
import bb.system 1.2

// Equalizer, as scene 7. BlackBerry 10's MediaPlayer only exposes the system EQ presets
// (MediaPlayer::equalizerPreset), so there are no per-band sliders: the screen offers an
// on/off switch, the preset picker and quick preset chips, and says so honestly.
Page {
    id: pg
    property variant nav
    property string tabName: "eq"
    property variant names: player.eqNames
    property int lastOn: player.setting("eqLast", 1)
    actionBarVisibility: ChromeVisibility.Hidden

    function choose(i) {
        player.setEqPreset(i);
        if (i > 0) {
            pg.lastOn = i;
            player.setSetting("eqLast", i);
        }
    }
    function indexOf(name) {
        for (var i = 0; i < pg.names.length; ++i) if (pg.names[i] == name) return i;
        return -1;
    }

    attachedObjects: [
        SystemListDialog {
            id: picker
            title: "Chọn preset"
            confirmButton.label: "Chọn"
            cancelButton.label: "Huỷ"
            onFinished: {
                if (value != SystemUiResult.ConfirmButtonSelection) return;
                var sel = picker.selectedIndices;
                if (sel.length > 0) pg.choose(sel[0]);
            }
        }
    ]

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
            titleText: "Equalizer"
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
                leftPadding: 24
                rightPadding: 24
                topPadding: 6
                bottomPadding: 16

                // on / off
                Container {
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 80
                    layout: DockLayout {}
                    OxCard {
                        color: "#1C1633"
                        borderColor: "#3A2D66"
                        radius: 20
                    }
                    Label {
                        text: "Bật Equalizer"
                        translationX: 24
                        verticalAlignment: VerticalAlignment.Center
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 7
                        textStyle.fontWeight: FontWeight.Bold
                    }
                    ToggleButton {
                        horizontalAlignment: HorizontalAlignment.Right
                        verticalAlignment: VerticalAlignment.Center
                        translationX: -20
                        checked: player.eqPreset != 0
                        onCheckedChanged: {
                            if (checked && player.eqPreset == 0) pg.choose(pg.lastOn > 0 ? pg.lastOn : 1);
                            else if (!checked && player.eqPreset != 0) pg.choose(0);
                        }
                    }
                }

                // current preset (tap = list of all presets)
                Container {
                    topMargin: 14
                    horizontalAlignment: HorizontalAlignment.Fill
                    preferredHeight: 76
                    layout: DockLayout {}
                    OxCard {
                        color: "#241C45"
                        borderColor: "#5B3FA8"
                        radius: 20
                    }
                    Label {
                        text: pg.names[player.eqPreset]
                        translationX: 24
                        verticalAlignment: VerticalAlignment.Center
                        textStyle.color: Color.create("#F5F2FF")
                        textStyle.fontSize: FontSize.PointValue
                        textStyle.fontSizeValue: 7
                    }
                    ImageView {
                        imageSource: "asset:///images/onyx/o_down.png"
                        filterColor: Color.create("#F5F2FF")
                        horizontalAlignment: HorizontalAlignment.Right
                        verticalAlignment: VerticalAlignment.Center
                        translationX: -24
                        preferredWidth: 34
                        preferredHeight: 34
                    }
                    navigation.focusPolicy: NavigationFocusPolicy.Focusable
                    navigation.defaultHighlightEnabled: true
                    eventHandlers: [
                        TrackpadHandler {
                            onTrackpad: {
                                if (event.trackpadEventType != TrackpadEventType.Press) return;
                                picker.clearList();
                                for (var i = 0; i < pg.names.length; ++i) picker.appendItem(pg.names[i], true, i == player.eqPreset);
                                picker.show();
                            }
                        }
                    ]
                    gestureHandlers: [
                        TapHandler {
                            onTapped: {
                                picker.clearList();
                                for (var i = 0; i < pg.names.length; ++i) picker.appendItem(pg.names[i], true, i == player.eqPreset);
                                picker.show();
                            }
                        }
                    ]
                }

                // quick presets
                Label {
                    topMargin: 18
                    text: "Preset nhanh"
                    textStyle.color: Color.create("#C084FC")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 6.5
                    textStyle.fontWeight: FontWeight.Bold
                }
                Container {
                    topMargin: 6
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxChip {
                        text: "Flat"
                        selected: player.eqPreset == 0
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(0)
                    }
                    OxChip {
                        leftMargin: 12
                        text: "Rock"
                        selected: player.eqPreset == pg.indexOf("Rock")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Rock"))
                    }
                    OxChip {
                        leftMargin: 12
                        text: "Jazz"
                        selected: player.eqPreset == pg.indexOf("Jazz")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Jazz"))
                    }
                    OxChip {
                        leftMargin: 12
                        text: "Dance"
                        selected: player.eqPreset == pg.indexOf("Dance")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Dance"))
                    }
                }
                Container {
                    topMargin: 12
                    horizontalAlignment: HorizontalAlignment.Fill
                    layout: StackLayout {
                        orientation: LayoutOrientation.LeftToRight
                    }
                    OxChip {
                        text: "Tăng bass"
                        selected: player.eqPreset == pg.indexOf("Tăng bass")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Tăng bass"))
                    }
                    OxChip {
                        leftMargin: 12
                        text: "Hip-Hop"
                        selected: player.eqPreset == pg.indexOf("Hip-Hop")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Hip-Hop"))
                    }
                    OxChip {
                        leftMargin: 12
                        text: "Acoustic"
                        selected: player.eqPreset == pg.indexOf("Acoustic")
                        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                        onClicked: pg.choose(pg.indexOf("Acoustic"))
                    }
                }

                Label {
                    topMargin: 20
                    multiline: true
                    text: "BlackBerry 10 chỉ cho ứng dụng dùng các preset âm thanh có sẵn của hệ thống (" + pg.names.length + " preset), không chỉnh được từng dải tần riêng lẻ. Preset được lưu và áp dụng cho mọi bài."
                    textStyle.color: Color.create("#A79CC0")
                    textStyle.fontSize: FontSize.PointValue
                    textStyle.fontSizeValue: 5.2
                }
            }
        }

        OxMini {
            bottomPadding: 8
            onOpenNow: pg.nav.openNowPlaying()
        }
    }
}
