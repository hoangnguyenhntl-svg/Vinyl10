import bb.cascades 1.2

// Bottom navigation: Home / Library / Player / Visual / Settings
Container {
    id: nb
    property string current: ""
    signal tab(string name)

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    topPadding: 8
    bottomPadding: 8
    layout: StackLayout {
        orientation: LayoutOrientation.LeftToRight
    }
    OxButton {
        small: true
        iconSize: 24
        icon: "asset:///images/onyx/os_home.png"
        text: "Home"
        selected: nb.current == "home"
        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        onClicked: nb.tab("home")
    }
    OxButton {
        leftMargin: 6
        small: true
        iconSize: 24
        icon: "asset:///images/onyx/os_library.png"
        text: "Library"
        selected: nb.current == "library"
        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        onClicked: nb.tab("library")
    }
    OxButton {
        leftMargin: 6
        small: true
        iconSize: 24
        icon: "asset:///images/onyx/os_player.png"
        text: "Player"
        selected: nb.current == "player"
        active: player.hasCurrent
        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        onClicked: nb.tab("player")
    }
    OxButton {
        leftMargin: 6
        small: true
        iconSize: 24
        icon: "asset:///images/onyx/os_visual.png"
        text: "Visual"
        selected: nb.current == "visual"
        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        onClicked: nb.tab("visual")
    }
    OxButton {
        leftMargin: 6
        small: true
        iconSize: 24
        icon: "asset:///images/onyx/os_settings.png"
        text: "Settings"
        selected: nb.current == "settings"
        layoutProperties: StackLayoutProperties { spaceQuota: 1 }
        onClicked: nb.tab("settings")
    }
}
