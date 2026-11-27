import bb.cascades 1.3

// 64 px ONYX header: [←]  title  [search]. Flat line icons, bold white title.
// titleImage is kept for compatibility: the old pixel heading names map to text titles.
Container {
    id: hdr
    property string titleImage: ""
    property string titleText: ""
    property bool showBack: true
    property bool showSearch: true
    property string backIcon: "asset:///images/onyx/o_back.png"
    property string searchIcon: "asset:///images/onyx/o_search.png"
    signal back()
    signal search()

    function titleFor(img) {
        var map = {
            "h_home": "ONYX Music", "h_library": "Thư viện", "h_songs": "Tất cả bài hát",
            "h_favs": "Yêu thích", "h_albums": "Album", "h_artists": "Nghệ sĩ",
            "h_folders": "Thư mục", "h_search": "Tìm kiếm", "h_now": "Đang phát",
            "h_visual": "Phổ âm", "h_queue": "Hàng đợi", "h_settings": "Cài đặt",
            "h_recent": "Nghe gần đây"
        };
        var m = /(h_[a-z]+)\.png$/.exec(img);
        return m && map[m[1]] ? map[m[1]] : "";
    }

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 8
    rightPadding: 8
    topPadding: 6
    bottomPadding: 2

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 56
        layout: DockLayout {}
        OxButton {
            visible: hdr.showBack
            flat: true
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            preferredWidth: 60
            preferredHeight: 56
            icon: hdr.backIcon
            iconSize: 32
            onClicked: hdr.back()
        }
        Label {
            text: hdr.titleText != "" ? hdr.titleText : hdr.titleFor(hdr.titleImage)
            horizontalAlignment: hdr.showBack ? HorizontalAlignment.Center : HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            leftMargin: 0
            translationX: hdr.showBack ? 0 : 12
            maxWidth: 520
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: hdr.showBack ? 8 : 9.5
            textStyle.fontWeight: FontWeight.Bold
        }
        OxButton {
            visible: hdr.showSearch
            flat: true
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            preferredWidth: 60
            preferredHeight: 56
            icon: hdr.searchIcon
            iconSize: 32
            onClicked: hdr.search()
        }
    }
}
