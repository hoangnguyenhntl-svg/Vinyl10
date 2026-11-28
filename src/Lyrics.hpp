#ifndef LYRICS_HPP
#define LYRICS_HPP

#include <QObject>
#include <QVariant>

// Reads lyrics stored next to the audio file:
//   <dir>/<name>.lrc, <dir>/Lyrics/<name>.lrc, <dir>/<name>.txt
// .lrc "[mm:ss.xx]text" lines are synced (t in ms); plain text gives unsynced lines (t = -1).
class Lyrics : public QObject
{
    Q_OBJECT
public:
    explicit Lyrics(QObject *parent = 0) : QObject(parent) {}

    // [{t, text}] sorted by time; empty when no lyrics file exists
    Q_INVOKABLE QVariantList load(const QString &audioPath) const;
    // where the app looks, for the "no lyrics" message
    Q_INVOKABLE QString hint(const QString &audioPath) const;
};

#endif
