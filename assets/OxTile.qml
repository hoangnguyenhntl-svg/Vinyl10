import bb.cascades 1.4

// Home shortcut tile (scene 1): rounded card, violet icon, label, count.
Container {
    id: tl
    property string icon: ""
    property string text: ""
    property string count: ""
    property bool pressedNow: false
    signal clicked()

    preferredHeight: 136
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {}

    OxCard {
        color: tl.pressedNow ? "#1C1633" : "#1C1633"
        borderColor: tl.pressedNow ? "#00DDF5" : "#2E2650"
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        ImageView {
            imageSource: tl.icon
            filterColor: Color.create("#D946EF")
            preferredWidth: 46
            preferredHeight: 46
            horizontalAlignment: HorizontalAlignment.Center
        }
        Label {
            text: tl.text
            topMargin: 4
            bottomMargin: 0
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 6
            textStyle.fontWeight: FontWeight.Bold
        }
        Label {
            text: tl.count
            topMargin: 0
            horizontalAlignment: HorizontalAlignment.Center
            textStyle.color: Color.create("#C9C0E0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 5.4
        }
    }
    onTouch: {
        if (event.isDown()) tl.pressedNow = true;
        else if (event.isUp() || event.isCancel()) tl.pressedNow = false;
    }
    // BlackBerry Classic trackpad: can take focus (system highlight), click = tap
    navigation.focusPolicy: NavigationFocusPolicy.Focusable
    navigation.defaultHighlightEnabled: true
    eventHandlers: [
        TrackpadHandler {
            onTrackpad: {
                if (event.trackpadEventType == TrackpadEventType.Press) tl.clicked();
            }
        }
    ]
    gestureHandlers: [
        TapHandler {
            onTapped: tl.clicked()
        }
    ]
}
