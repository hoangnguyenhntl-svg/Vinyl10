import bb.cascades 1.3

// ONYX header, as in the scene mockups (G:\Muzix app bb10\Ảnh ChatGPT 22_57_*.png):
//   logo: true  ->  [≡ / ←]     [logo] Title      [♡] [🔍 / ⋮]
//   logo: false ->  [←]  Title (left aligned)           [⋮]
// titleImage is kept for compatibility: the old pixel heading names map to text titles.
Container {
    id: hdr
    property string titleImage: ""
    property string titleText: ""
    property bool logo: false
    property bool showBack: true
    property bool showSearch: true
    property string backIcon: "asset:///images/onyx/o_back.png"
    property string searchIcon: "asset:///images/onyx/o_search.png"
    property string extraIcon: ""
    property string extraColor: "#F5F2FF"
    signal back()
    signal search()
    signal extra()

    function titleFor(img) {
        var map = {
            "h_home": "ONYX Music", "h_library": "Thư viện", "h_songs": "Tất cả bài hát",
            "h_favs": "Yêu thích", "h_albums": "Album", "h_artists": "Nghệ sĩ",
            "h_folders": "Thư mục", "h_search": "Tìm kiếm", "h_now": "Đang phát",
            "h_visual": "Visualize", "h_queue": "Hàng đợi", "h_settings": "Cài đặt",
            "h_recent": "Nghe gần đây"
        };
        var m = /(h_[a-z]+)\.png$/.exec(img);
        return m && map[m[1]] ? map[m[1]] : "";
    }
    property string title: hdr.titleText != "" ? hdr.titleText : hdr.titleFor(hdr.titleImage)

    horizontalAlignment: HorizontalAlignment.Fill
    leftPadding: 8
    rightPadding: 8
    topPadding: 6
    bottomPadding: 2

    Container {
        horizontalAlignment: HorizontalAlignment.Fill
        preferredHeight: 60
        layout: DockLayout {}

        OxButton {
            visible: hdr.showBack
            flat: true
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            preferredWidth: 64
            preferredHeight: 60
            icon: hdr.backIcon
            iconSize: 36
            onClicked: hdr.back()
        }

        // centred: [logo] Title
        Container {
            visible: hdr.logo
            horizontalAlignment: HorizontalAlignment.Center
            verticalAlignment: VerticalAlignment.Center
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            ImageView {
                imageSource: "asset:///images/onyx/logo.png"
                preferredWidth: 40
                preferredHeight: 40
                verticalAlignment: VerticalAlignment.Center
            }
            Label {
                text: hdr.title
                leftMargin: 12
                maxWidth: 420
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#F5F2FF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 8.5
                textStyle.fontWeight: FontWeight.Bold
            }
        }

        // left aligned title after the back arrow
        Label {
            visible: !hdr.logo
            text: hdr.title
            horizontalAlignment: HorizontalAlignment.Left
            verticalAlignment: VerticalAlignment.Center
            translationX: hdr.showBack ? 80 : 12
            maxWidth: 480
            textStyle.color: Color.create("#F5F2FF")
            textStyle.fontSize: FontSize.PointValue
            textStyle.fontSizeValue: 9
            textStyle.fontWeight: FontWeight.Bold
        }

        Container {
            horizontalAlignment: HorizontalAlignment.Right
            verticalAlignment: VerticalAlignment.Center
            layout: StackLayout {
                orientation: LayoutOrientation.LeftToRight
            }
            OxButton {
                visible: hdr.extraIcon != ""
                flat: true
                preferredWidth: 60
                preferredHeight: 60
                icon: hdr.extraIcon
                iconColor: hdr.extraColor
                iconSize: 36
                onClicked: hdr.extra()
            }
            OxButton {
                visible: hdr.showSearch
                flat: true
                preferredWidth: 60
                preferredHeight: 60
                icon: hdr.searchIcon
                iconSize: 36
                onClicked: hdr.search()
            }
        }
    }
}
