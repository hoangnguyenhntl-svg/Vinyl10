APP_NAME = Vinyl

CONFIG += qt warn_on cascades10
QT += declarative gui

LIBS += -lbbcascades -lbb -lbbmultimedia -lQtGui
INCLUDEPATH += src
INCLUDEPATH += $$(QNX_TARGET)/usr/include/qt4/QtGui

HEADERS += \
    src/Library.hpp \
    src/Player.hpp \
    src/TagReader.hpp

SOURCES += \
    src/main.cpp \
    src/Library.cpp \
    src/Player.cpp \
    src/TagReader.cpp

OTHER_FILES += \
    bar-descriptor.xml \
    assets/main.qml \
    assets/ListPage.qml \
    assets/NowPlaying.qml \
    assets/MiniPlayer.qml \
    assets/IconButton.qml \
    assets/TabPill.qml \
    assets/TrackRow.qml

TRANSLATIONS = $$quote($${TARGET}.ts)
