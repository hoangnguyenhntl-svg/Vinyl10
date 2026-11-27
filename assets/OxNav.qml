import bb.cascades 1.3

// Bottom navigation card: Trang chủ / Thư viện / Đang phát / Phổ âm / Cài đặt
Container {
    id: nb
    property string current: ""
    signal tab(string name)

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 10
    rightPadding: 10
    topPadding: 6
    bottomPadding: 6

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 80
        layout: DockLayout {}
        ImageView {
            imageSource: "asset:///images/onyx/card.amd"
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
        }
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            verticalAlignment: VerticalAlignment.Fill
            leftPadding: 6
            rightPadding: 6
            topPadding: 5
            bottomPadding: 5
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                vertical: true
                flat: nb.current != "home"
                selected: nb.current == "home"
                preferredHeight: 70
                iconSize: 30
                iconColor: nb.current == "home" ? "#FFFFFF" : "#A79CC0"
                icon: "asset:///images/onyx/o_home.png"
                text: "Trang chủ"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: nb.tab("home")
            }
            OxButton {
                leftMargin: 4
                vertical: true
                flat: nb.current != "library"
                selected: nb.current == "library"
                preferredHeight: 70
                iconSize: 30
                iconColor: nb.current == "library" ? "#FFFFFF" : "#A79CC0"
                icon: "asset:///images/onyx/o_library.png"
                text: "Thư viện"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: nb.tab("library")
            }
            OxButton {
                leftMargin: 4
                vertical: true
                flat: nb.current != "player"
                selected: nb.current == "player"
                active: player.hasCurrent
                preferredHeight: 70
                iconSize: 30
                iconColor: nb.current == "player" ? "#FFFFFF" : "#A79CC0"
                icon: "asset:///images/onyx/o_player.png"
                text: "Đang phát"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: nb.tab("player")
            }
            OxButton {
                leftMargin: 4
                vertical: true
                flat: nb.current != "visual"
                selected: nb.current == "visual"
                preferredHeight: 70
                iconSize: 30
                iconColor: nb.current == "visual" ? "#FFFFFF" : "#A79CC0"
                icon: "asset:///images/onyx/o_visual.png"
                text: "Phổ âm"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: nb.tab("visual")
            }
            OxButton {
                leftMargin: 4
                vertical: true
                flat: nb.current != "settings"
                selected: nb.current == "settings"
                preferredHeight: 70
                iconSize: 30
                iconColor: nb.current == "settings" ? "#FFFFFF" : "#A79CC0"
                icon: "asset:///images/onyx/o_settings.png"
                text: "Cài đặt"
                layoutProperties: StackLayoutProperties { spaceQuota: 1 }
                onClicked: nb.tab("settings")
            }
        }
    }
}
