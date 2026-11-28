import bb.cascades 1.4

// List card used by Library (scene 4) and Settings (scene 10):
//   [icon box]  Title            count  /  [icon box] Title + subtitle   >
Container {
    id: lc
    property string icon: ""
    property string text: ""
    property string subtitle: ""
    property string count: ""
    property bool chevron: false
    property bool selected: false
    property bool active: true
    property bool pressedNow: false
    signal clicked()

    horizontalAlignment: HorizontalAlignment.Fill
    preferredHeight: lc.subtitle != "" ? 82 : 70
    layout: DockLayout {}

    OxCard {
        color: lc.pressedNow ? "#1C1633" : (lc.selected ? "#2B1F55" : "#1C1633")
        borderColor: lc.pressedNow ? "#00DDF5" : (lc.selected ? "#A855F7" : "#2E2650")
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        rightPadding: 18
        opacity: lc.active ? 1.0 : 0.4
        layout: StackLayout {
            orientation: LayoutOrientation.LeftToRight
        }
        // icon box (slightly lighter rounded square on the left)
        Container {
            preferredWidth: 84
            minWidth: 84
            verticalAlignment: VerticalAlignment.Fill
            layout: DockLayout {}
            OxCard {
                color: "#2A2245"
                borderColor: ""
            }
            ImageView {
                imageSource: lc.icon
                filterColor: Color.create(lc.selected ? "#D946EF" : "#F5F2FF")
                preferredWidth: 40
                preferredHeight: 40
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
            }
        }
        Container {
            leftPadding: 18
            verticalAlignment: VerticalAlignment.Center
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Label {
                text: lc.text
                bottomMargin: 0
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 7
                textStyle.fontWeight: FontWeight.Bold
            }
            Label {
                visible: lc.subtitle != ""
                text: lc.subtitle
                topMargin: 0
                textStyle.color: Color.create("#C9C0E0")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 5.4
            }
        }
        Label {
            visible: lc.count != ""
            text: lc.count
            verticalAlignment: VerticalAlignment.Center
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 6.5
        }
        ImageView {
            visible: lc.chevron
            imageSource: "asset:///images/onyx/o_right.png"
            filterColor: Color.create("#F5F2FF")
            preferredWidth: 30
            preferredHeight: 30
            verticalAlignment: VerticalAlignment.Center
        }
    }
    onTouch: {
        if (!lc.active) return;
        if (event.isDown()) lc.pressedNow = true;
        else if (event.isUp() || event.isCancel()) lc.pressedNow = false;
    }
    // BlackBerry Classic trackpad: can take focus (system highlight), click = tap
    navigation.focusPolicy: NavigationFocusPolicy.Focusable
    navigation.defaultHighlightEnabled: true
    eventHandlers: [
        TrackpadHandler {
            onTrackpad: {
                if (event.trackpadEventType == TrackpadEventType.Press && lc.active) lc.clicked();
            }
        }
    ]
    gestureHandlers: [
        TapHandler {
            onTapped: if (lc.active) lc.clicked()
        }
    ]
}
