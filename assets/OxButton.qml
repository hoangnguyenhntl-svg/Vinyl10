import bb.cascades 1.3

// ONYX rounded button: 9-slice card background, line icon (tinted) + text.
// selected = purple pill, pressed = cyan outline, active=false = dimmed (visible disabled state).
// flat = no background (header / transport icons), round = gradient play circle.
// vertical = icon above the text (bottom navigation).
Container {
    id: btn
    property string icon: ""
    property string text: ""
    property bool selected: false
    property bool active: true
    property bool small: false
    property bool flat: false
    property bool round: false
    property bool vertical: false
    property int iconSize: btn.small ? 32 : 40
    property string iconColor: btn.selected ? "#FFFFFF" : "#F5F2FF"
    property bool center: true
    property string note: ""          // muted text on the right (counts)
    signal clicked()

    property bool pressedNow: false
    preferredHeight: btn.small ? 52 : 64
    horizontalAlignment: HorizontalAlignment.Fill
    layout: DockLayout {}

    ImageView {
        visible: !btn.flat && !btn.round
        imageSource: btn.pressedNow ? "asset:///images/onyx/card_press.amd" : (btn.selected ? "asset:///images/onyx/pill_sel.amd" : "asset:///images/onyx/card.amd")
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
    }
    ImageView {
        visible: btn.round
        imageSource: "asset:///images/onyx/play_circle.png"
        preferredWidth: btn.preferredHeight
        preferredHeight: btn.preferredHeight
        horizontalAlignment: HorizontalAlignment.Center
        verticalAlignment: VerticalAlignment.Center
        opacity: btn.pressedNow ? 0.7 : 1.0
    }

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill
        leftPadding: btn.vertical ? 2 : 14
        rightPadding: btn.vertical ? 2 : 14
        layout: DockLayout {}
        Container {
            horizontalAlignment: btn.center ? HorizontalAlignment.Center : HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            opacity: btn.active ? (btn.flat && btn.pressedNow ? 0.6 : 1.0) : 0.35
            layout: StackLayout {
                orientation: btn.vertical ? LayoutOrientation.TopToBottom : LayoutOrientation.LeftToRight
            }
            ImageView {
                visible: btn.icon != ""
                imageSource: btn.icon
                filterColor: Color.create(btn.iconColor)
                preferredWidth: btn.iconSize
                preferredHeight: btn.iconSize
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
            }
            Label {
                visible: btn.text != ""
                text: btn.text
                leftMargin: btn.icon != "" && !btn.vertical ? 10 : 0
                topMargin: 0
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create(btn.selected ? "#FFFFFF" : (btn.vertical ? "#A79CC0" : "#F5F2FF"))
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: btn.vertical ? 4.6 : (btn.small ? 5.5 : 6.5)
                textStyle.fontWeight: btn.selected || !btn.vertical ? FontWeight.Bold : FontWeight.Normal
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
