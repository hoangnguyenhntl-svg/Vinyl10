import bb.cascades 1.2

// 64 px ONYX header: [◀]  pixel title (image) or text title  [🔍], purple rule below.
Container {
    id: hdr
    property string titleImage: ""
    property string titleText: ""
    property bool showBack: true
    property bool showSearch: true
    signal back()
    signal search()

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 16
    rightPadding: 16
    topPadding: 8

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 52
        layout: DockLayout {}
        OxButton {
            visible: hdr.showBack
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            preferredWidth: 52
            preferredHeight: 52
            icon: "asset:///images/onyx/os_back.png"
            iconSize: 28
            small: true
            onClicked: hdr.back()
        }
        ImageView {
            visible: hdr.titleImage != ""
            imageSource: hdr.titleImage
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Center
        }
        Label {
            visible: hdr.titleImage == ""
            text: hdr.titleText
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Center
            maxWidth: 500
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 8
            textStyle.fontWeight: FontWeight.Bold
        }
        OxButton {
            visible: hdr.showSearch
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            preferredWidth: 52
            preferredHeight: 52
            icon: "asset:///images/onyx/os_search.png"
            iconSize: 28
            small: true
            onClicked: hdr.search()
        }
    }
    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        topMargin: 8
        preferredHeight: 2
        background: Color.create("#5E3592")
    }
}
