#include "Library.hpp"
#include "TagReader.hpp"

#include <QDir>
#include <QDirIterator>
#include <QFile>
#include <QFileInfo>
#include <QDataStream>
#include <QDateTime>
#include <QImage>
#include <QPainter>
#include <QPainterPath>
#include <QCryptographicHash>
#include <QtConcurrentRun>
#include <QSet>
#include <QHash>
#include <QUrl>

namespace {

const quint32 CACHE_VERSION = 3;

QStringList scanRoots()
{
    return QStringList()
        << "/accounts/1000/shared/music"
        << "/accounts/1000/shared/downloads"
        << "/accounts/1000/shared/documents"
        << "/accounts/1000/removable/sdcard";
}

bool isAudio(const QString &suffix)
{
    static QSet<QString> exts;
    if (exts.isEmpty())
        exts << "mp3" << "flac" << "m4a" << "mp4" << "aac" << "ogg" << "wav" << "wma" << "amr";
    return exts.contains(suffix.toLower());
}

void boxBlur(QImage &img, int r)
{
    if (r < 1) return;
    const int w = img.width(), h = img.height();
    QVector<QRgb> line(qMax(w, h));
    for (int pass = 0; pass < 2; ++pass) {
        const bool horiz = pass == 0;
        const int n = horiz ? w : h, m = horiz ? h : w;
        for (int j = 0; j < m; ++j) {
            for (int i = 0; i < n; ++i)
                line[i] = horiz ? img.pixel(i, j) : img.pixel(j, i);
            int sr = 0, sg = 0, sb = 0;
            const int win = 2 * r + 1;
            for (int k = -r; k <= r; ++k) {
                QRgb c = line[qBound(0, k, n - 1)];
                sr += qRed(c); sg += qGreen(c); sb += qBlue(c);
            }
            for (int i = 0; i < n; ++i) {
                QRgb out = qRgb(sr / win, sg / win, sb / win);
                if (horiz) img.setPixel(i, j, out); else img.setPixel(j, i, out);
                QRgb add = line[qMin(i + r + 1, n - 1)];
                QRgb sub = line[qMax(i - r, 0)];
                sr += qRed(add) - qRed(sub);
                sg += qGreen(add) - qGreen(sub);
                sb += qBlue(add) - qBlue(sub);
            }
        }
    }
}

QImage squareCrop(const QImage &src, int size)
{
    QImage s = src.scaled(size, size, Qt::KeepAspectRatioByExpanding, Qt::SmoothTransformation);
    return s.copy((s.width() - size) / 2, (s.height() - size) / 2, size, size);
}

QImage rounded(const QImage &src, int size, qreal radius)
{
    QImage sq = squareCrop(src, size);
    QImage out(size, size, QImage::Format_ARGB32_Premultiplied);
    out.fill(0);
    QPainter p(&out);
    p.setRenderHint(QPainter::Antialiasing, true);
    p.setRenderHint(QPainter::SmoothPixmapTransform, true);
    QPainterPath path;
    path.addRoundedRect(QRectF(0, 0, size, size), radius, radius);
    p.setClipPath(path);
    p.drawImage(0, 0, sq);
    p.end();
    return out;
}

QImage blurredBackground(const QImage &src)
{
    QImage small = squareCrop(src, 48).convertToFormat(QImage::Format_RGB32);
    boxBlur(small, 3);
    boxBlur(small, 3);
    QImage big = small.scaled(360, 360, Qt::IgnoreAspectRatio, Qt::SmoothTransformation)
                      .convertToFormat(QImage::Format_RGB32);
    boxBlur(big, 12);
    boxBlur(big, 12);
    // darken towards the bottom and soften saturation, like the reference UI
    const int h = big.height(), w = big.width();
    for (int y = 0; y < h; ++y) {
        const qreal t = qreal(y) / (h - 1);
        const qreal bright = 0.78 - 0.48 * t;           // 0.78 top -> 0.30 bottom
        QRgb *row = reinterpret_cast<QRgb *>(big.scanLine(y));
        for (int x = 0; x < w; ++x) {
            const int r = qRed(row[x]), g = qGreen(row[x]), b = qBlue(row[x]);
            const int grey = (r * 30 + g * 59 + b * 11) / 100;
            const qreal sat = 0.72;
            int nr = int((grey + (r - grey) * sat) * bright + 18 * (1 - t));
            int ng = int((grey + (g - grey) * sat) * bright + 10 * (1 - t));
            int nb = int((grey + (b - grey) * sat) * bright + 10 * (1 - t));
            row[x] = qRgb(qBound(0, nr, 255), qBound(0, ng, 255), qBound(0, nb, 255));
        }
    }
    return big;
}

QByteArray folderArt(const QString &dirPath)
{
    QDir d(dirPath);
    QStringList imgs = d.entryList(QStringList() << "*.jpg" << "*.jpeg" << "*.png", QDir::Files);
    static const char *pref[] = {"cover", "folder", "front", "albumart", 0};
    for (int i = 0; pref[i]; ++i) {
        foreach (const QString &n, imgs) {
            if (n.toLower().startsWith(pref[i])) {
                QFile f(d.filePath(n));
                if (f.size() < 8 * 1024 * 1024 && f.open(QIODevice::ReadOnly)) return f.readAll();
            }
        }
    }
    return QByteArray();
}

// Writes cover / thumb / bg images, returns key or empty on failure.
QString storeCover(const QByteArray &bytes, const QString &coverDir)
{
    if (bytes.size() < 64) return QString();
    QCryptographicHash h(QCryptographicHash::Md5);
    h.addData(bytes.left(256 * 1024));
    h.addData(QByteArray::number(bytes.size()));
    const QString key = QString::fromLatin1(h.result().toHex().left(16));
    const QString cover = coverDir + "/" + key + ".png";
    if (QFile::exists(cover)) return key;

    QImage img;
    if (!img.loadFromData(bytes)) return QString();
    rounded(img, 360, 22).save(cover, "PNG");
    rounded(img, 96, 12).save(coverDir + "/" + key + "_t.png", "PNG");
    blurredBackground(img).save(coverDir + "/" + key + "_bg.jpg", "JPG", 88);
    return key;
}

TrackList doScan(TrackList cached, QString coverDir)
{
    QHash<QString, QVariantMap> byPath;
    foreach (const QVariantMap &t, cached) byPath.insert(t.value("path").toString(), t);

    QHash<QString, QString> folderKeys; // dir -> cover key from folder art (cached per scan)
    TrackList out;
    foreach (const QString &root, scanRoots()) {
        if (!QDir(root).exists()) continue;
        QDirIterator it(root, QDir::Files | QDir::NoDotAndDotDot, QDirIterator::Subdirectories);
        while (it.hasNext()) {
            const QString path = it.next();
            const QFileInfo fi = it.fileInfo();
            if (!isAudio(fi.suffix())) continue;
            if (path.contains("/.") || path.contains("/Android/") || path.contains("/ringtones/", Qt::CaseInsensitive))
                continue;
            if (fi.size() < 32 * 1024) continue;

            const uint mtime = fi.lastModified().toTime_t();
            QHash<QString, QVariantMap>::const_iterator c = byPath.constFind(path);
            if (c != byPath.constEnd() && c->value("mtime").toUInt() == mtime &&
                c->value("size").toLongLong() == fi.size()) {
                const QString ck = c->value("coverKey").toString();
                if (ck.isEmpty() || QFile::exists(coverDir + "/" + ck + ".png")) {
                    out << *c;
                    continue;
                }
            }

            TagInfo tag = TagReader::read(path, true);
            QString key = storeCover(tag.cover, coverDir);
            if (key.isEmpty()) {
                const QString dir = fi.absolutePath();
                if (!folderKeys.contains(dir)) folderKeys.insert(dir, storeCover(folderArt(dir), coverDir));
                key = folderKeys.value(dir);
            }
            QVariantMap m;
            m["path"] = path;
            m["dir"] = fi.absolutePath();
            m["title"] = tag.title;
            m["artist"] = tag.artist;
            m["album"] = tag.album;
            m["albumArtist"] = tag.albumArtist;
            m["year"] = tag.year;
            m["trackNo"] = tag.trackNo;
            m["discNo"] = tag.discNo;
            m["duration"] = tag.durationMs;
            m["format"] = tag.format;
            m["coverKey"] = key;
            m["mtime"] = mtime;
            m["size"] = fi.size();
            out << m;
        }
    }
    return out;
}

bool trackLess(const QVariant &a, const QVariant &b)
{
    const QVariantMap x = a.toMap(), y = b.toMap();
    int c = QString::localeAwareCompare(x.value("title").toString(), y.value("title").toString());
    return c < 0;
}

bool albumOrderLess(const QVariantMap &x, const QVariantMap &y)
{
    int dx = x.value("discNo").toInt(), dy = y.value("discNo").toInt();
    if (dx != dy) return dx < dy;
    int tx = x.value("trackNo").toInt(), ty = y.value("trackNo").toInt();
    if (tx != ty) return (tx == 0 ? 9999 : tx) < (ty == 0 ? 9999 : ty);
    return QString::localeAwareCompare(x.value("title").toString(), y.value("title").toString()) < 0;
}

} // namespace

Library::Library(QObject *parent)
    : QObject(parent), m_scanning(false)
{
    QDir().mkpath(dataDir() + "/covers");
    connect(&m_watcher, SIGNAL(finished()), this, SLOT(onScanFinished()));
    loadCache();
    rebuild();
}

Library::~Library()
{
    m_watcher.waitForFinished();
}

QString Library::dataDir()
{
    return QDir::homePath(); // /accounts/1000/appdata/<app>/data
}

QString Library::formatDuration(qint64 ms) const
{
    if (ms <= 0) return QString::fromLatin1("--:--");
    qint64 s = ms / 1000;
    if (s >= 3600)
        return QString("%1:%2:%3").arg(s / 3600).arg((s / 60) % 60, 2, 10, QChar('0')).arg(s % 60, 2, 10, QChar('0'));
    return QString("%1:%2").arg(s / 60).arg(s % 60, 2, 10, QChar('0'));
}

void Library::rescan()
{
    if (m_scanning) return;
    m_scanning = true;
    emit scanningChanged();
    m_watcher.setFuture(QtConcurrent::run(doScan, m_tracks, dataDir() + "/covers"));
}

void Library::onScanFinished()
{
    m_tracks = m_watcher.result();
    saveCache();
    rebuild();
    m_scanning = false;
    emit scanningChanged();
}

void Library::loadCache()
{
    QFile f(dataDir() + "/library.dat");
    if (!f.open(QIODevice::ReadOnly)) return;
    QDataStream s(&f);
    s.setVersion(QDataStream::Qt_4_8);
    quint32 ver = 0;
    s >> ver;
    if (ver != CACHE_VERSION) return;
    QVariantList list;
    s >> list;
    m_tracks.clear();
    foreach (const QVariant &v, list) m_tracks << v.toMap();
}

void Library::saveCache() const
{
    QFile f(dataDir() + "/library.dat");
    if (!f.open(QIODevice::WriteOnly | QIODevice::Truncate)) return;
    QDataStream s(&f);
    s.setVersion(QDataStream::Qt_4_8);
    QVariantList list;
    foreach (const QVariantMap &m, m_tracks) list << m;
    s << CACHE_VERSION << list;
}

QVariantMap Library::decorate(const QVariantMap &raw) const
{
    QVariantMap m = raw;
    const QString ck = raw.value("coverKey").toString();
    const QString base = dataDir() + "/covers/" + ck;
    m["cover"] = ck.isEmpty() ? QString() : QUrl::fromLocalFile(base + ".png").toString();
    m["thumb"] = ck.isEmpty() ? QString() : QUrl::fromLocalFile(base + "_t.png").toString();
    m["bg"] = ck.isEmpty() ? QString() : QUrl::fromLocalFile(base + "_bg.jpg").toString();
    m["durationText"] = formatDuration(raw.value("duration").toLongLong());
    m["albumKey"] = raw.value("dir").toString() + "|" + raw.value("album").toString().toLower();
    m["search"] = fold(raw.value("title").toString() + " " + raw.value("artist").toString() + " " + raw.value("album").toString());
    return m;
}

void Library::rebuild()
{
    m_decorated.clear();
    m_albums.clear();
    m_albumOrder.clear();
    m_artists.clear();
    m_artistOrder.clear();
    m_folders.clear();
    m_folderOrder.clear();

    QMap<QString, TrackList> albumTracks;
    foreach (const QVariantMap &raw, m_tracks) {
        QVariantMap t = decorate(raw);
        m_decorated << t;
        albumTracks[t.value("albumKey").toString()] << t;

        const QString an = t.value("artist").toString();
        const QString ak = an.toLower();
        QVariantMap &ar = m_artists[ak];
        if (ar.isEmpty()) { ar["name"] = an; ar["count"] = 0; }
        ar["count"] = ar.value("count").toInt() + 1;
        if (ar.value("thumb").toString().isEmpty()) {
            ar["thumb"] = t.value("thumb");
            ar["cover"] = t.value("cover");
            ar["bg"] = t.value("bg");
        }

        const QString dir = raw.value("dir").toString();
        QVariantMap &fo = m_folders[dir];
        if (fo.isEmpty()) {
            fo["path"] = dir;
            QString nm = dir.section(QLatin1Char('/'), -1, -1, QString::SectionSkipEmpty);
            fo["name"] = nm.isEmpty() ? dir : nm;
            fo["where"] = dir.startsWith(QLatin1String("/accounts/1000/removable")) ? QString::fromUtf8("Thẻ nhớ") : QString::fromUtf8("Máy");
            fo["count"] = 0;
        }
        fo["count"] = fo.value("count").toInt() + 1;
        if (fo.value("thumb").toString().isEmpty()) fo["thumb"] = t.value("thumb");
    }
    qSort(m_decorated.begin(), m_decorated.end(), trackLess);

    QList<QPair<QString, QString> > order; // sort label, key
    for (QMap<QString, TrackList>::iterator it = albumTracks.begin(); it != albumTracks.end(); ++it) {
        TrackList &list = it.value();
        qSort(list.begin(), list.end(), albumOrderLess);
        qint64 total = 0;
        QMap<QString, int> artistVotes, formatVotes;
        QString year, albumArtist, cover, thumb, bg;
        foreach (const QVariantMap &t, list) {
            total += t.value("duration").toLongLong();
            artistVotes[t.value("artist").toString()]++;
            formatVotes[t.value("format").toString()]++;
            if (year.isEmpty()) year = t.value("year").toString();
            if (albumArtist.isEmpty()) albumArtist = t.value("albumArtist").toString();
            if (cover.isEmpty() && !t.value("cover").toString().isEmpty()) {
                cover = t.value("cover").toString();
                thumb = t.value("thumb").toString();
                bg = t.value("bg").toString();
            }
        }
        if (albumArtist.isEmpty())
            albumArtist = artistVotes.size() == 1 ? artistVotes.begin().key() : QString::fromUtf8("Nhiều nghệ sĩ");
        QString fmt; int best = 0;
        for (QMap<QString, int>::const_iterator f = formatVotes.constBegin(); f != formatVotes.constEnd(); ++f)
            if (f.value() > best) { best = f.value(); fmt = f.key(); }

        QStringList meta;
        if (!year.isEmpty()) meta << year;
        meta << QString::fromUtf8("%1 bài").arg(list.size());
        if (total > 0) meta << QString::fromUtf8("%1 phút").arg((total + 30000) / 60000);

        QVariantMap a;
        a["key"] = it.key();
        a["title"] = list.first().value("album");
        a["artist"] = albumArtist;
        a["year"] = year;
        a["count"] = list.size();
        a["meta"] = meta.join(QString::fromUtf8(" • "));
        a["format"] = fmt;
        a["cover"] = cover;
        a["thumb"] = thumb;
        a["bg"] = bg;
        m_albums.insert(it.key(), a);
        order << qMakePair(a.value("title").toString().toLower(), it.key());
    }
    // simple alphabetical by album title
    for (int i = 1; i < order.size(); ++i)
        for (int j = i; j > 0 && QString::localeAwareCompare(order[j].first, order[j - 1].first) < 0; --j)
            order.swap(j, j - 1);
    for (int i = 0; i < order.size(); ++i) m_albumOrder << order[i].second;

    QStringList names = m_artists.keys();
    for (int i = 1; i < names.size(); ++i)
        for (int j = i; j > 0 && QString::localeAwareCompare(names[j], names[j - 1]) < 0; --j)
            names.swap(j, j - 1);
    m_artistOrder = names;

    QStringList dirs = m_folders.keys();
    for (int i = 1; i < dirs.size(); ++i)
        for (int j = i; j > 0 && QString::localeAwareCompare(m_folders[dirs[j]].value("name").toString().toLower(),
                                                             m_folders[dirs[j - 1]].value("name").toString().toLower()) < 0; --j)
            dirs.swap(j, j - 1);
    m_folderOrder = dirs;

    emit libraryChanged();
}

QVariantList Library::albums() const
{
    QVariantList out;
    foreach (const QString &k, m_albumOrder) out << m_albums.value(k);
    return out;
}

QVariantList Library::artists() const
{
    QVariantList out;
    foreach (const QString &k, m_artistOrder) {
        QVariantMap a = m_artists.value(k);
        a["meta"] = QString::fromUtf8("%1 bài").arg(a.value("count").toInt());
        out << a;
    }
    return out;
}

QVariantList Library::tracks(const QString &filter) const
{
    const QString f = fold(filter.trimmed());
    if (f.isEmpty()) return m_decorated;
    QVariantList out;
    foreach (const QVariant &v, m_decorated) {
        if (v.toMap().value("search").toString().contains(f)) out << v;
    }
    return out;
}

QVariantMap Library::album(const QString &key) const
{
    return m_albums.value(key);
}

QVariantList Library::albumTracks(const QString &key) const
{
    TrackList list;
    foreach (const QVariant &v, m_decorated) {
        const QVariantMap t = v.toMap();
        if (t.value("albumKey").toString() == key) list << t;
    }
    qSort(list.begin(), list.end(), albumOrderLess);
    QVariantList out;
    foreach (const QVariantMap &t, list) out << t;
    return out;
}

QVariantMap Library::artist(const QString &name) const
{
    return m_artists.value(name.toLower());
}

QVariantList Library::artistTracks(const QString &name) const
{
    QVariantList out;
    const QString k = name.toLower();
    foreach (const QVariant &v, m_decorated)
        if (v.toMap().value("artist").toString().toLower() == k) out << v;
    return out;
}

QVariantList Library::tracksByPaths(const QVariantList &paths) const
{
    QHash<QString, QVariant> idx;
    foreach (const QVariant &v, m_decorated) idx.insert(v.toMap().value("path").toString(), v);
    QVariantList out;
    foreach (const QVariant &p, paths) {
        QHash<QString, QVariant>::const_iterator it = idx.constFind(p.toString());
        if (it != idx.constEnd()) out << it.value();
    }
    return out;
}

QVariantList Library::folders() const
{
    QVariantList out;
    foreach (const QString &k, m_folderOrder) {
        QVariantMap f = m_folders.value(k);
        f["meta"] = QString::fromUtf8("%1 bài · %2").arg(f.value("count").toInt()).arg(f.value("where").toString());
        out << f;
    }
    return out;
}

QVariantList Library::folderTracks(const QString &dir) const
{
    TrackList list;
    foreach (const QVariant &v, m_decorated) {
        const QVariantMap t = v.toMap();
        if (t.value("dir").toString() == dir) list << t;
    }
    qSort(list.begin(), list.end(), albumOrderLess);
    QVariantList out;
    foreach (const QVariantMap &t, list) out << t;
    return out;
}

QString Library::fold(const QString &s)
{
    const QString d = s.normalized(QString::NormalizationForm_D);
    QString out;
    out.reserve(d.size());
    for (int i = 0; i < d.size(); ++i) {
        QChar c = d.at(i);
        if (c.category() == QChar::Mark_NonSpacing) continue;
        if (c.unicode() == 0x0111) c = QLatin1Char('d');
        else if (c.unicode() == 0x0110) c = QLatin1Char('D');
        out.append(c);
    }
    return out.toLower();
}