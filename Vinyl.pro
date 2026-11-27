APP_NAME = Vinyl

CONFIG += qt warn_on cascades10
QT += declarative gui

LIBS += -lbbcascades -lbb -lbbmultimedia -lQtGui
# BlackBerry Hub (UDS). The library is unifieddatasourcec, not uds.
LIBS += -lunifieddatasourcec
INCLUDEPATH += src
# minimp3 / dr_flac are C99
QMAKE_CFLAGS += -Wc,-std=gnu99
INCLUDEPATH += $$(QNX_TARGET)/usr/include/qt4/QtGui

HEADERS += \
    src/Library.hpp \
    src/Player.hpp \
    src/TagReader.hpp \
    src/Spectrum.hpp \
    src/HubNowPlaying.hpp

SOURCES += \
    src/main.cpp \
    src/Library.cpp \
    src/Player.cpp \
    src/TagReader.cpp \
    src/Spectrum.cpp \
    src/HubNowPlaying.cpp \
    src/decoders.c

OTHER_FILES += \
    bar-descriptor.xml \
    assets/main.qml \
    assets/ListPage.qml \
    assets/NowPlaying.qml \
    assets/MiniPlayer.qml \
    assets/IconButton.qml \
    assets/TabPill.qml \
    assets/PxHeader.qml \
    assets/PxNumber.qml \
    assets/PxHearts.qml \
    assets/PxTile.qml \
    assets/PxVisualizer.qml \
    assets/VisBar.qml \
    assets/TrackRow.qml

TRANSLATIONS = $$quote($${TARGET}.ts)
