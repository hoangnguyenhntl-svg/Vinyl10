import bb.cascades 1.4

// Rounded preset chip (scene 7): teal when selected.
Container {
    id: ch
    property string text: ""
    property bool selected: false
    property bool pressedNow: false
    signal clicked()

    preferredHeight: 64
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {}

    OxCard {
        color: ch.selected ? "#0F5E5A" : "#1C1633"
        borderColor: ch.pressedNow ? "#00DDF5" : (ch.selected ? "#2DD4BF" : "#3A2D66")
        radius: 22
    }
    Label {
        text: ch.text
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        textStyle.color: Color.create("#F5F2FF")
        textStyle.fontSize: FontSize.PointValue
        textStyle.fontSizeValue: 6.5
    }
    onTouch: {
        if (event.isDown()) ch.pressedNow = true;
        else if (event.isUp() || event.isCancel()) ch.pressedNow = false;
    }
    // BlackBerry Classic trackpad: can take focus (system highlight), click = tap
    navigation.focusPolicy: NavigationFocusPolicy.Focusable
    navigation.defaultHighlightEnabled: true
    eventHandlers: [
        TrackpadHandler {
            onTrackpad: {
                if (event.trackpadEventType == TrackpadEventType.Press) ch.clicked();
            }
        }
    ]
    gestureHandlers: [
        TapHandler {
            onTapped: ch.clicked()
        }
    ]
}
