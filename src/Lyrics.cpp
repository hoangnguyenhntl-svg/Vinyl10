#include "Lyrics.hpp"

#include <QFile>
#include <QFileInfo>
#include <QDir>
#include <QRegExp>
#include <QStringList>
#include <QTextCodec>
#include <QtAlgorithms>
#include <QDebug>

namespace {

QString decode(const QByteArray &raw)
{
    QByteArray b = raw;
    if (b.startsWith("\xEF\xBB\xBF")) b = b.mid(3);
    // UTF-8 if it round-trips without replacement characters, else Vietnamese Windows-1258
    QTextCodec::ConverterState st;
    QTextCodec *utf8 = QTextCodec::codecForName("UTF-8");
    const QString u = utf8->toUnicode(b.constData(), b.size(), &st);
    if (st.invalidChars == 0) return u;
    QTextCodec *vn = QTextCodec::codecForName("windows-1258");
    if (vn) return vn->toUnicode(b);
    return QString::fromLatin1(b);
}

bool lessByTime(const QVariant &a, const QVariant &b)
{
    return a.toMap().value("t").toInt() < b.toMap().value("t").toInt();
}

QStringList candidates(const QString &audioPath)
{
    const QFileInfo fi(audioPath);
    const QString dir = fi.absolutePath();
    const QString base = fi.completeBaseName();
    QStringList c;
    c << dir + "/" + base + ".lrc" << dir + "/" + base + ".LRC"
      << dir + "/Lyrics/" + base + ".lrc" << dir + "/lyrics/" + base + ".lrc"
      << dir + "/" + base + ".txt";
    return c;
}

} // namespace

QString Lyrics::hint(const QString &audioPath) const
{
    const QFileInfo fi(audioPath);
    return fi.completeBaseName() + ".lrc";
}

QVariantList Lyrics::load(const QString &audioPath) const
{
    QVariantList out;
    if (audioPath.isEmpty()) return out;
    QString file;
    foreach (const QString &c, candidates(audioPath))
        if (QFile::exists(c)) { file = c; break; }
    if (file.isEmpty()) return out;

    QFile f(file);
    if (f.size() > 512 * 1024 || !f.open(QIODevice::ReadOnly)) return out;
    const QString text = decode(f.readAll());
    f.close();

    QRegExp tag("\\[(\\d{1,3}):(\\d{1,2})(?:[.:](\\d{1,3}))?\\]");
    QRegExp meta("^\\[[a-zA-Z]+:.*\\]$");
    QVariantList synced, plain;
    foreach (QString line, text.split(QRegExp("\r\n|\n|\r"))) {
        line = line.trimmed();
        if (line.isEmpty() || meta.exactMatch(line)) continue;
        QList<int> times;
        // leading time tags, e.g. "[00:12.30][01:02.00]text"
        while (tag.indexIn(line) == 0) {
            int ms = tag.cap(1).toInt() * 60000 + tag.cap(2).toInt() * 1000;
            const QString frac = tag.cap(3);
            if (!frac.isEmpty()) ms += frac.length() == 1 ? frac.toInt() * 100 : (frac.length() == 2 ? frac.toInt() * 10 : frac.toInt());
            times << ms;
            line = line.mid(tag.matchedLength()).trimmed();
        }
        line = line.trimmed();
        if (times.isEmpty()) {
            QVariantMap m;
            m["t"] = -1;
            m["text"] = line;
            plain << m;
        } else {
            foreach (int t, times) {
                QVariantMap m;
                m["t"] = t;
                m["text"] = line;
                synced << m;
            }
        }
    }
    if (!synced.isEmpty()) {
        qStableSort(synced.begin(), synced.end(), lessByTime);
        out = synced;
    } else {
        out = plain;
    }
    qDebug() << "[Lyrics]" << file << out.size() << "lines" << (synced.isEmpty() ? "unsynced" : "synced");
    return out;
}
