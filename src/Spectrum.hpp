#ifndef SPECTRUM_HPP
#define SPECTRUM_HPP

#include <QThread>
#include <QString>
#include <QByteArray>

// Decodes a track (MP3 / FLAC) in a background thread and computes a 24-band spectrum
// "film" at FPS frames per second (one byte 0..255 per band). Results are cached on disk.
// The BB10 MediaPlayer gives no access to the PCM it plays, so we decode the file a second
// time just for analysis and look frames up by playback position.
class Spectrum : public QThread
{
    Q_OBJECT
public:
    enum { BANDS = 24, FPS = 20 };

    explicit Spectrum(QObject *parent = 0);
    ~Spectrum();

    static bool canAnalyze(const QString &path);
    void analyze(const QString &path);   // cancels any running analysis
    void cancel();

Q_SIGNALS:
    // data = frames * BANDS bytes; empty when the file could not be analysed
    void analyzed(const QString &path, const QByteArray &data);

protected:
    void run();

private:
    QByteArray compute(const QString &path);
    QString cachePath(const QString &path) const;

    QString m_path;
    volatile bool m_abort;
};

#endif
