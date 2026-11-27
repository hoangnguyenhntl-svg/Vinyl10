import bb.cascades 1.3

// Library hub: counts for every collection + scan.
Page {
    id: pg
    property variant nav
    property string tabName: "library"
    actionBarVisibility: ChromeVisibility.Hidden

    Container {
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
            titleImage: "asset:///images/onyx/h_library.png"
            onBack: pg.nav.pop()
            onSearch: pg.nav.openSearch()
        }

        ScrollView {
            horizontalAlignment: HorizontalAlignment.Fill
            layoutProperties: StackLayoutProperties {
                spaceQuota: 1
            }
            Container {
                horizontalAlignment: HorizontalAlignment.Fill
                leftPadding: 16
                rightPadding: 16
                topPadding: 10
                OxButton {
                    center: false
                    icon: "asset:///images/onyx/os_song.png"
                    iconSize: 28
                    text: "Tất cả bài hát"
                    note: "" + library.trackCount
                    onClicked: pg.nav.openTracks("all", "", "")
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_album.png"
                    iconSize: 28
                    text: "Album"
                    note: "" + library.albumCount
                    onClicked: pg.nav.openAlbums()
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_artist.png"
                    iconSize: 28
                    text: "Nghệ sĩ"
                    note: "" + library.artistCount
                    onClicked: pg.nav.openGroups("artist")
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_folder.png"
                    iconSize: 28
                    text: "Thư mục"
                    note: "" + library.folderCount
                    onClicked: pg.nav.openGroups("folder")
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_heart.png"
                    iconSize: 28
                    text: "Yêu thích"
                    note: "" + player.favorites.length
                    onClicked: pg.nav.openTracks("favs", "", "")
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_queue.png"
                    iconSize: 28
                    text: "Hàng đợi"
                    note: "" + player.queue.length
                    onClicked: pg.nav.openQueue()
                }
                OxButton {
                    topMargin: 8
                    center: false
                    icon: "asset:///images/onyx/os_playlist.png"
                    iconSize: 28
                    text: "Playlist"
                    note: "sắp có"
                    active: false
                }
                OxButton {
                    topMargin: 8
                    bottomMargin: 10
                    center: false
                    icon: "asset:///images/onyx/os_refresh.png"
                    iconSize: 28
                    text: library.scanning ? "Đang quét nhạc…" : "Quét lại nhạc"
                    active: !library.scanning
                    onClicked: library.rescan()
                }
            }
        }

        OxMini {
            onOpenNow: pg.nav.openNowPlaying()
        }
        OxNav {
            current: "library"
            onTab: pg.nav.goTab(name)
        }
    }
}
