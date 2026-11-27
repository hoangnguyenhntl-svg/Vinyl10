import bb.cascades 1.2

// One column of the pixel visualizer (height in px, pink when already played).
Container {
    id: vb
    property int level: 4
    property bool played: false

    verticalAlignment: VerticalAlignment.Bottom
    layoutProperties: StackLayoutProperties {
        spaceQuota: 1
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 4
        background: vb.played ? Color.create("#D7678D") : Color.create("#9E88BF")
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: Math.max(0, vb.level - 4)
        background: vb.played ? Color.create("#F29BB5") : Color.create("#CDB9E0")
    }
}
