import bb.cascades 1.3

// Library, as scene 4: header, wave banner titled "Thư viện", list cards with counts.
Page {
    id: pg
    property variant nav
    property string tabName: "library"
    actionBarVisibility: ChromeVisibility.Hidden

    function fmt(n) {
        var s = "" + n;
        var out = "";
        while (s.length > 3) {
            out = "." + s.substr(s.length - 3) + out;
            s = s.substr(0, s.length - 3);
        }
        return s + out;
    }

    Container {
        OxFocusSink {}
        background: pageBg.imagePaint
        attachedObjects: [
            ImagePaintDefinition {
                id: pageBg
                imageSource: "asset:///images/onyx/bg.png"
            }
        ]
        horizontalAlignment: HorizontalAlignment.Fill
        verticalAlignment: VerticalAlignment.Fill

        OxHeader {
            logo: true
            titleText: "ONYX Music"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        // banner with the section title
        Container {
            horizontalAlignment: HorizontalAlignment.Fill
            preferredHeight: 100
            layout: DockLayout {}
            ImageView {
                imageSource: "asset:///images/onyx/banner.png"
                horizontalAlignment: HorizontalAlignment.Fill
                verticalAlignment: VerticalAlignment.Fill
                scalingMethod: ScalingMethod.AspectFill
                opacity: 0.85
            }
            Label {
                text: "Thư viện"
                horizontalAlignment: HorizontalAlignment.Center
                verticalAlignment: VerticalAlignment.Center
                textStyle.color: Color.create("#FFFFFF")
                textStyle.fontSize: FontSize.PointValue
                textStyle.fontSizeValue: 9
                textStyle.fontWeight: FontWeight.Bold
            }
        }

        ScrollView {
            horizontalAlignment: HorizontalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 22
                rightPadding: 22
                topPadding: 12
                bottomPadding: 12
                OxListCard {
                    selected: true
                    icon: "asset:///images/onyx/o_song.png"
                    text: "Tất cả bài hát"
                    count: pg.fmt(library.trackCount)
                    onClicked: pg.nav.openTracks("all", "", "")
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_album.png"
                    text: "Album"
                    count: pg.fmt(library.albumCount)
                    onClicked: pg.nav.openAlbums()
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_artist.png"
                    text: "Nghệ sĩ"
                    count: pg.fmt(library.artistCount)
                    onClicked: pg.nav.openGroups("artist")
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_playlist.png"
                    text: "Playlist"
                    count: pg.fmt(playlists.count)
                    onClicked: pg.nav.openPlaylists()
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_heart_off.png"
                    text: "Yêu thích"
                    count: pg.fmt(player.favorites.length)
                    onClicked: pg.nav.openTracks("favs", "", "")
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_folder.png"
                    text: "Thư mục"
                    count: pg.fmt(library.folderCount)
                    onClicked: pg.nav.openGroups("folder")
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_queue.png"
                    text: "Hàng đợi"
                    count: pg.fmt(player.queue.length)
                    onClicked: pg.nav.openQueue()
                }
                OxListCard {
                    topMargin: 10
                    icon: "asset:///images/onyx/o_refresh.png"
                    text: library.scanning ? "Đang quét nhạc…" : "Quét lại nhạc"
                    active: !library.scanning
                    onClicked: library.rescan()
                }
            }
        }
    }
}
