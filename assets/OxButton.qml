import bb.cascades 1.2

// ONYX bordered pixel button: optional white pixel icon (tinted) + text.
// selected = purple fill, active = disabled look (spec: visible disabled state), pressed = cyan border.
Container {
    id: btn
    property string icon: ""
    property string text: ""
    property bool selected: false
    property bool active: true
    property bool small: false
    property int iconSize: btn.small ? 32 : 40
    property string iconColor: "#F5F2FF"
    property bool center: true
    property string note: ""          // muted text on the right (counts)
    signal clicked()

    property bool pressedNow: false
    preferredHeight: btn.small ? 52 : 64
    horizontalAlignment: HorizontalAlignment.Fill
    background: btn.pressedNow ? Color.create("#00DDF5") : (btn.selected ? Color.create("#A855F7") : Color.create(btn.active ? "#5E3592" : "#2E2445"))
    leftPadding: 3
    rightPadding: 3
    topPadding: 3
    bottomPadding: 3
    layout: DockLayout {}

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        background: btn.selected ? Color.create("#9333EA") : Color.create("#191329")
        leftPadding: 12
        rightPadding: 12
        layout: DockLayout {}
        Container {
            horizontalAlignment: btn.center ? HorizontalAlignment.Center : HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            opacity: btn.active ? 1.0 : 0.35
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                visible: btn.icon != ""
                imageSource: btn.icon
                filterColor: Color.create(btn.iconColor)
                preferredWidth: btn.iconSize
                preferredHeight: btn.iconSize
                verticalAlignment: VerticalAlignment.Center
            }
            Label {
                visible: btn.text != ""
                text: btn.text
                leftMargin: btn.icon != "" ? 10 : 0
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: btn.small ? 5.5 : 6.5
            }
        }
        Label {
            visible: btn.note != ""
            text: btn.note
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            opacity: btn.active ? 1.0 : 0.5
            textStyle.color: Color.create("#A79CC0")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: btn.small ? 5 : 5.8
        }
    }

    onTouch: {
        if (!btn.active) return;
        if (event.isDown()) btn.pressedNow = true;
        else if (event.isUp() || event.isCancel()) btn.pressedNow = false;
    }
    gestureHandlers: [
        TapHandler {
            onTapped: if (btn.active) btn.clicked()
        }
    ]
}
