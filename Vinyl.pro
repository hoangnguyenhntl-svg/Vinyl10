APP_NAME = Vinyl

CONFIG += qt warn_on cascades10
QT += declarative gui

LIBS += -lbbcascades -lbb -lbbmultimedia -lQtGui
# BlackBerry Hub (UDS). The library is unifieddatasourcec, not uds.
LIBS += -lunifieddatasourcec -lbbsystem
INCLUDEPATH += src
# minimp3 / dr_flac are C99
QMAKE_CFLAGS += -Wc,-std=gnu99
INCLUDEPATH += $$(QNX_TARGET)/usr/include/qt4/QtGui

HEADERS += \
    src/Library.hpp \
    src/Player.hpp \
    src/TagReader.hpp \
    src/Spectrum.hpp \
    src/HubNowPlaying.hpp \
    src/Playlists.hpp \
    src/Lyrics.hpp

SOURCES += \
    src/main.cpp \
    src/Library.cpp \
    src/Player.cpp \
    src/TagReader.cpp \
    src/Spectrum.cpp \
    src/HubNowPlaying.cpp \
    src/Playlists.cpp \
    src/Lyrics.cpp \
    src/decoders.c

OTHER_FILES += \
    bar-descriptor.xml \
    assets/main.qml \
    assets/OxAlbums.qml \
    assets/OxBar.qml \
    assets/OxButton.qml \
    assets/OxCard.qml \
    assets/OxChip.qml \
    assets/OxCircleBar.qml \
    assets/OxCoverContent.qml \
    assets/OxCoverMulti.qml \
    assets/OxCoverSingle.qml \
    assets/OxEq.qml \
    assets/OxGroups.qml \
    assets/OxHeader.qml \
    assets/OxLibrary.qml \
    assets/OxListCard.qml \
    assets/OxLyrics.qml \
    assets/OxMenu.qml \
    assets/OxMini.qml assets/OxParticle.qml assets/OxFocusSink.qml \
    assets/OxNow.qml \
    assets/OxPlaylists.qml \
    assets/OxQueue.qml \
    assets/OxRow.qml \
    assets/OxSearch.qml \
    assets/OxSeek.qml \
    assets/OxSettings.qml \
    assets/OxSpectrum.qml \
    assets/OxTile.qml \
    assets/OxTracks.qml \
    assets/OxVisual.qml \
    assets/OxVizThumb.qml

TRANSLATIONS = $$quote($${TARGET}.ts)
