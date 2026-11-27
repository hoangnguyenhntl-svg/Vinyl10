#include "TagReader.hpp"

#include <QFile>
#include <QFileInfo>
#include <QDir>
#include <QTextCodec>
#include <string.h>

namespace {

quint32 be32(const uchar *p) { return (quint32(p[0]) << 24) | (quint32(p[1]) << 16) | (quint32(p[2]) << 8) | quint32(p[3]); }
quint32 be24(const uchar *p) { return (quint32(p[0]) << 16) | (quint32(p[1]) << 8) | quint32(p[2]); }
quint32 le32(const uchar *p) { return (quint32(p[3]) << 24) | (quint32(p[2]) << 16) | (quint32(p[1]) << 8) | quint32(p[0]); }
quint32 syncsafe(const uchar *p) { return ((p[0] & 0x7f) << 21) | ((p[1] & 0x7f) << 14) | ((p[2] & 0x7f) << 7) | (p[3] & 0x7f); }

QString latin1OrUtf8(const QByteArray &b)
{
    // Many Vietnamese files store UTF-8 in "latin1" frames; prefer UTF-8 when it decodes cleanly.
    QTextCodec *utf8 = QTextCodec::codecForName("UTF-8");
    QTextCodec::ConverterState st;
    QString s = utf8->toUnicode(b.constData(), b.size(), &st);
    if (st.invalidChars == 0)
        return s;
    return QString::fromLatin1(b.constData(), b.size());
}

QString decodeText(int enc, const QByteArray &raw)
{
    QByteArray b = raw;
    QString s;
    switch (enc) {
    case 1: { // UTF-16 with BOM
        QTextCodec *c = QTextCodec::codecForName("UTF-16");
        s = c->toUnicode(b);
        break;
    }
    case 2: {
        QTextCodec *c = QTextCodec::codecForName("UTF-16BE");
        s = c->toUnicode(b);
        break;
    }
    case 3:
        s = QString::fromUtf8(b.constData(), b.size());
        break;
    default:
        s = latin1OrUtf8(b);
    }
    // strip terminators / multiple values separated by NUL -> keep first
    int z = s.indexOf(QChar(0));
    if (z >= 0) s.truncate(z);
    return s.trimmed();
}

int leadingInt(const QString &s)
{
    int v = 0, i = 0;
    while (i < s.size() && s.at(i).isDigit()) { v = v * 10 + s.at(i).digitValue(); ++i; }
    return v;
}

// find end of a NUL-terminated string in given encoding, return index after terminator
int skipTerminated(const QByteArray &d, int pos, int enc)
{
    if (enc == 1 || enc == 2) {
        for (int i = pos; i + 1 < d.size(); i += 2)
            if (d.at(i) == 0 && d.at(i + 1) == 0) return i + 2;
        return d.size();
    }
    int i = d.indexOf('\0', pos);
    return i < 0 ? d.size() : i + 1;
}

QByteArray unsync(const QByteArray &in)
{
    QByteArray out;
    out.reserve(in.size());
    for (int i = 0; i < in.size(); ++i) {
        out.append(in.at(i));
        if (uchar(in.at(i)) == 0xFF && i + 1 < in.size() && in.at(i + 1) == 0) ++i;
    }
    return out;
}

void parseId3v2(const QByteArray &tag, int ver, bool wantCover, TagInfo &t, int &bestPicType)
{
    int pos = 0;
    const int hdr = (ver == 2) ? 6 : 10;
    while (pos + hdr <= tag.size()) {
        const uchar *p = reinterpret_cast<const uchar *>(tag.constData()) + pos;
        if (p[0] == 0) break;
        QByteArray id;
        quint32 size;
        if (ver == 2) {
            id = QByteArray(reinterpret_cast<const char *>(p), 3);
            size = be24(p + 3);
        } else {
            id = QByteArray(reinterpret_cast<const char *>(p), 4);
            size = (ver == 4) ? syncsafe(p + 4) : be32(p + 4);
        }
        pos += hdr;
        if (size == 0 || pos + int(size) > tag.size()) break;
        QByteArray data = tag.mid(pos, size);
        pos += size;

        if (id.at(0) == 'T' && data.size() > 1) {
            QString v = decodeText(uchar(data.at(0)), data.mid(1));
            if (id == "TIT2" || id == "TT2") t.title = v;
            else if (id == "TPE1" || id == "TP1") t.artist = v;
            else if (id == "TALB" || id == "TAL") t.album = v;
            else if (id == "TPE2" || id == "TP2") t.albumArtist = v;
            else if (id == "TRCK" || id == "TRK") t.trackNo = leadingInt(v);
            else if (id == "TPOS" || id == "TPA") t.discNo = leadingInt(v);
            else if ((id == "TYER" || id == "TYE" || id == "TDRC") && t.year.isEmpty()) t.year = v.left(4);
        } else if (wantCover && (id == "APIC" || id == "PIC") && data.size() > 4) {
            int enc = uchar(data.at(0));
            int i;
            if (id == "PIC") i = 4; // enc + 3-char format
            else i = skipTerminated(data, 1, 0); // mime is latin1
            if (i >= data.size()) continue;
            int picType = uchar(data.at(i));
            i = skipTerminated(data, i + 1, enc);
            if (i >= data.size()) continue;
            // prefer front cover (3), else first picture
            if (bestPicType != 3 && (t.cover.isEmpty() || picType == 3)) {
                t.cover = data.mid(i);
                bestPicType = picType;
            }
        }
    }
}

void parseId3v1(QFile &f, TagInfo &t)
{
    if (f.size() < 128) return;
    f.seek(f.size() - 128);
    QByteArray b = f.read(128);
    if (!b.startsWith("TAG")) return;
    if (t.title.isEmpty()) t.title = latin1OrUtf8(b.mid(3, 30)).remove(QChar(0)).trimmed();
    if (t.artist.isEmpty()) t.artist = latin1OrUtf8(b.mid(33, 30)).remove(QChar(0)).trimmed();
    if (t.album.isEmpty()) t.album = latin1OrUtf8(b.mid(63, 30)).remove(QChar(0)).trimmed();
    if (t.year.isEmpty()) t.year = QString::fromLatin1(b.mid(93, 4)).remove(QChar(0)).trimmed();
    if (t.trackNo == 0 && b.at(125) == 0 && b.at(126) != 0) t.trackNo = uchar(b.at(126));
}

// Returns size of ID3v2 tag (incl. header) at current position 0, 0 if none.
qint64 readId3v2(QFile &f, bool wantCover, TagInfo &t)
{
    f.seek(0);
    QByteArray h = f.read(10);
    if (h.size() < 10 || !h.startsWith("ID3")) return 0;
    const uchar *p = reinterpret_cast<const uchar *>(h.constData());
    int ver = p[3];
    int flags = p[5];
    quint32 size = syncsafe(p + 6);
    qint64 total = 10 + size + ((flags & 0x10) ? 10 : 0);
    if (ver < 2 || ver > 4 || size > 64u * 1024u * 1024u) return total;
    QByteArray tag = f.read(size);
    if (ver < 4 && (flags & 0x80)) tag = unsync(tag);
    if (flags & 0x40) { // extended header
        if (tag.size() >= 4) {
            const uchar *e = reinterpret_cast<const uchar *>(tag.constData());
            quint32 es = (ver == 4) ? syncsafe(e) : be32(e) + 4;
            tag = tag.mid(es);
        }
    }
    int best = -1;
    parseId3v2(tag, ver, wantCover, t, best);
    return total;
}

void mp3Duration(QFile &f, qint64 start, TagInfo &t)
{
    static const int brV1[16] = {0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320, 0};
    static const int brV2[16] = {0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160, 0};
    static const int srTab[3][3] = {{44100, 48000, 32000}, {22050, 24000, 16000}, {11025, 12000, 8000}};

    f.seek(start);
    QByteArray buf = f.read(64 * 1024);
    const uchar *d = reinterpret_cast<const uchar *>(buf.constData());
    for (int i = 0; i + 4 < buf.size(); ++i) {
        if (d[i] != 0xFF || (d[i + 1] & 0xE0) != 0xE0) continue;
        int verBits = (d[i + 1] >> 3) & 3;    // 3=MPEG1, 2=MPEG2, 0=MPEG2.5
        int layer = (d[i + 1] >> 1) & 3;      // 1=Layer III
        int brIdx = (d[i + 2] >> 4) & 15;
        int srIdx = (d[i + 2] >> 2) & 3;
        if (verBits == 1 || layer != 1 || brIdx == 0 || brIdx == 15 || srIdx == 3) continue;
        int vi = (verBits == 3) ? 0 : (verBits == 2 ? 1 : 2);
        int sr = srTab[vi][srIdx];
        int br = (vi == 0) ? brV1[brIdx] : brV2[brIdx];
        bool mono = ((d[i + 3] >> 6) & 3) == 3;
        int spf = (vi == 0) ? 1152 : 576;

        int xo = (vi == 0) ? (mono ? 21 : 36) : (mono ? 13 : 21);
        if (i + xo + 12 < buf.size() &&
            (memcmp(d + i + xo, "Xing", 4) == 0 || memcmp(d + i + xo, "Info", 4) == 0)) {
            quint32 flags = be32(d + i + xo + 4);
            if (flags & 1) {
                quint32 frames = be32(d + i + xo + 8);
                t.durationMs = qint64(frames) * spf * 1000 / sr;
                t.format = memcmp(d + i + xo, "Info", 4) == 0 ? QString("MP3 %1").arg(br) : QString("MP3 VBR");
                return;
            }
        }
        if (i + 36 + 18 < buf.size() && memcmp(d + i + 36, "VBRI", 4) == 0) {
            quint32 frames = be32(d + i + 36 + 14);
            t.durationMs = qint64(frames) * spf * 1000 / sr;
            t.format = "MP3 VBR";
            return;
        }
        qint64 audioBytes = f.size() - start - i;
        t.durationMs = audioBytes * 8 / br; // br in kbit/s -> ms
        t.format = QString("MP3 %1").arg(br);
        return;
    }
    t.format = "MP3";
}

void readFlac(QFile &f, qint64 start, bool wantCover, TagInfo &t)
{
    f.seek(start);
    if (f.read(4) != "fLaC") return;
    t.format = "FLAC";
    for (int guard = 0; guard < 128; ++guard) {
        QByteArray h = f.read(4);
        if (h.size() < 4) return;
        const uchar *p = reinterpret_cast<const uchar *>(h.constData());
        bool last = p[0] & 0x80;
        int type = p[0] & 0x7f;
        quint32 len = be24(p + 1);
        if (type == 0 && len >= 18) {
            QByteArray b = f.read(len);
            const uchar *s = reinterpret_cast<const uchar *>(b.constData());
            quint32 sr = (quint32(s[10]) << 12) | (quint32(s[11]) << 4) | (s[12] >> 4);
            int bps = (((s[12] & 1) << 4) | (s[13] >> 4)) + 1;
            quint64 samples = (quint64(s[13] & 0x0f) << 32) | be32(s + 14);
            if (sr) t.durationMs = qint64(samples * 1000 / sr);
            int khz = int((sr + 500) / 1000);
            if (sr == 44100) t.format = QString("FLAC %1/44.1").arg(bps);
            else t.format = QString("FLAC %1/%2").arg(bps).arg(khz);
        } else if (type == 4) {
            QByteArray b = f.read(len);
            const uchar *s = reinterpret_cast<const uchar *>(b.constData());
            int pos = 0;
            if (b.size() < 8) { if (last) return; continue; }
            quint32 vlen = le32(s);
            pos = 4 + vlen;
            if (pos + 4 > b.size()) { if (last) return; continue; }
            quint32 n = le32(s + pos);
            pos += 4;
            for (quint32 k = 0; k < n && pos + 4 <= b.size(); ++k) {
                quint32 cl = le32(s + pos);
                pos += 4;
                if (pos + int(cl) > b.size()) break;
                QString c = QString::fromUtf8(b.constData() + pos, cl);
                pos += cl;
                int eq = c.indexOf('=');
                if (eq <= 0) continue;
                QString key = c.left(eq).toUpper();
                QString val = c.mid(eq + 1).trimmed();
                if (key == "TITLE") t.title = val;
                else if (key == "ARTIST" && t.artist.isEmpty()) t.artist = val;
                else if (key == "ALBUM") t.album = val;
                else if (key == "ALBUMARTIST" || key == "ALBUM ARTIST") t.albumArtist = val;
                else if (key == "TRACKNUMBER") t.trackNo = leadingInt(val);
                else if (key == "DISCNUMBER") t.discNo = leadingInt(val);
                else if ((key == "DATE" || key == "YEAR") && t.year.isEmpty()) t.year = val.left(4);
            }
        } else if (type == 6 && wantCover) {
            QByteArray b = f.read(len);
            const uchar *s = reinterpret_cast<const uchar *>(b.constData());
            int pos = 0;
            if (b.size() < 32) { if (last) return; continue; }
            quint32 picType = be32(s); pos = 4;
            quint32 ml = be32(s + pos); pos += 4 + ml;
            if (pos + 4 > b.size()) { if (last) return; continue; }
            quint32 dl = be32(s + pos); pos += 4 + dl;
            pos += 16;
            if (pos + 4 > b.size()) { if (last) return; continue; }
            quint32 datalen = be32(s + pos); pos += 4;
            if (pos + int(datalen) <= b.size() && (t.cover.isEmpty() || picType == 3))
                t.cover = b.mid(pos, datalen);
        } else {
            f.seek(f.pos() + len);
        }
        if (last) return;
    }
}

// ---------- MP4 ----------
struct Mp4Ctx { TagInfo *t; bool wantCover; QFile *f; };

void mp4Walk(Mp4Ctx &c, qint64 start, qint64 end, int depth)
{
    qint64 pos = start;
    while (pos + 8 <= end && depth < 8) {
        c.f->seek(pos);
        QByteArray h = c.f->read(8);
        if (h.size() < 8) return;
        const uchar *p = reinterpret_cast<const uchar *>(h.constData());
        qint64 size = be32(p);
        QByteArray type = h.mid(4, 4);
        qint64 hdr = 8;
        if (size == 1) {
            QByteArray x = c.f->read(8);
            if (x.size() < 8) return;
            const uchar *q = reinterpret_cast<const uchar *>(x.constData());
            size = (qint64(be32(q)) << 32) | be32(q + 4);
            hdr = 16;
        } else if (size == 0) {
            size = end - pos;
        }
        if (size < hdr) return;
        qint64 body = pos + hdr, bodyEnd = pos + size;

        if (type == "moov" || type == "udta" || type == "ilst") {
            mp4Walk(c, body, bodyEnd, depth + 1);
        } else if (type == "meta") {
            mp4Walk(c, body + 4, bodyEnd, depth + 1);
        } else if (type == "mvhd") {
            QByteArray b = c.f->read(qMin<qint64>(size - hdr, 40));
            const uchar *s = reinterpret_cast<const uchar *>(b.constData());
            if (b.size() >= 32) {
                if (s[0] == 1) {
                    quint32 ts = be32(s + 20);
                    quint64 du = (quint64(be32(s + 24)) << 32) | be32(s + 28);
                    if (ts) c.t->durationMs = qint64(du * 1000 / ts);
                } else {
                    quint32 ts = be32(s + 12);
                    quint32 du = be32(s + 16);
                    if (ts) c.t->durationMs = qint64(quint64(du) * 1000 / ts);
                }
            }
        } else if (depth >= 3 && (uchar(type.at(0)) == 0xA9 || type == "aART" || type == "trkn" || type == "disk" || type == "covr")) {
            bool isCover = type == "covr";
            if (isCover && !c.wantCover) { pos += size; continue; }
            if (!isCover && size > 64 * 1024) { pos += size; continue; }
            QByteArray b = c.f->read(size - hdr);
            // inner 'data' atom: size4 'data' type4 locale4 payload
            if (b.size() >= 16 && b.mid(4, 4) == "data") {
                const uchar *s = reinterpret_cast<const uchar *>(b.constData());
                quint32 dsz = qMin<quint32>(be32(s), b.size());
                QByteArray payload = b.mid(16, dsz - 16);
                QString str = QString::fromUtf8(payload.constData(), payload.size()).trimmed();
                QByteArray tail = type.mid(1);
                if (isCover) { if (c.t->cover.isEmpty()) c.t->cover = payload; }
                else if (type == "aART") c.t->albumArtist = str;
                else if (type == "trkn" && payload.size() >= 4) c.t->trackNo = (uchar(payload.at(2)) << 8) | uchar(payload.at(3));
                else if (type == "disk" && payload.size() >= 4) c.t->discNo = (uchar(payload.at(2)) << 8) | uchar(payload.at(3));
                else if (tail == "nam") c.t->title = str;
                else if (tail == "ART") c.t->artist = str;
                else if (tail == "alb") c.t->album = str;
                else if (tail == "day") c.t->year = str.left(4);
            }
        }
        pos += size;
    }
}

void filenameFallback(const QString &path, TagInfo &t)
{
    QFileInfo fi(path);
    QString base = fi.completeBaseName();
    if (t.title.isEmpty()) {
        int dash = base.indexOf(" - ");
        if (dash > 0) {
            if (t.artist.isEmpty()) t.artist = base.left(dash).trimmed();
            t.title = base.mid(dash + 3).trimmed();
        } else {
            // strip leading track numbers like "05 " or "05. "
            QString s = base;
            int i = 0;
            while (i < s.size() && s.at(i).isDigit()) ++i;
            if (i > 0 && i < 4 && i < s.size() && (s.at(i) == ' ' || s.at(i) == '.' || s.at(i) == '-')) {
                if (t.trackNo == 0) t.trackNo = s.left(i).toInt();
                s = s.mid(i + 1).trimmed();
                if (s.startsWith('.') || s.startsWith('-')) s = s.mid(1).trimmed();
            }
            t.title = s;
        }
    }
    if (t.album.isEmpty()) t.album = fi.dir().dirName();
}

} // namespace

TagInfo TagReader::read(const QString &path, bool wantCover)
{
    TagInfo t;
    QFile f(path);
    if (!f.open(QIODevice::ReadOnly)) {
        filenameFallback(path, t);
        return t;
    }
    QString ext = QFileInfo(path).suffix().toLower();

    if (ext == "m4a" || ext == "mp4") {
        Mp4Ctx c = { &t, wantCover, &f };
        mp4Walk(c, 0, f.size(), 0);
        t.format = "M4A";
    } else {
        qint64 audioStart = readId3v2(f, wantCover, t);
        if (ext == "flac") {
            readFlac(f, audioStart, wantCover, t);
        } else if (ext == "mp3") {
            parseId3v1(f, t);
            mp3Duration(f, audioStart, t);
        } else {
            t.format = ext.toUpper();
        }
    }
    filenameFallback(path, t);
    if (t.artist.isEmpty()) t.artist = QString::fromUtf8("Không rõ nghệ sĩ");
    return t;
}
