#ifndef TAGREADER_HPP
#define TAGREADER_HPP

#include <QString>
#include <QByteArray>

// Minimal tag reader for MP3 (ID3v1/v2 + Xing/VBRI), FLAC (Vorbis comment + PICTURE)
// and MP4/M4A (ilst atoms). No external libraries: BB10 SDK has no taglib.
struct TagInfo
{
    QString title;
    QString artist;
    QString album;
    QString albumArtist;
    QString year;
    int trackNo;
    int discNo;
    qint64 durationMs;
    QString format;     // e.g. "FLAC 24/48", "MP3 320", "M4A"
    QByteArray cover;   // raw embedded image bytes (jpeg/png), may be empty

    TagInfo() : trackNo(0), discNo(0), durationMs(0) {}
};

class TagReader
{
public:
    static TagInfo read(const QString &path, bool wantCover);
};

#endif
