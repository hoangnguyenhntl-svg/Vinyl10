#ifndef PLAYER_HPP
#define PLAYER_HPP

#include <QObject>
#include <QVariant>
#include <QStringList>
#include <QByteArray>
#include <QElapsedTimer>
#include <QUrl>
#include <QTimer>
#include <QDateTime>
#include <bb/multimedia/MediaState>

namespace bb { namespace multimedia { class MediaPlayer; class NowPlayingConnection; } }
class Spectrum;
class HubNowPlaying;

class Player : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QVariantMap current READ current NOTIFY currentChanged)
    Q_PROPERTY(bool hasCurrent READ hasCurrent NOTIFY currentChanged)
    Q_PROPERTY(bool playing READ playing NOTIFY playingChanged)
    Q_PROPERTY(int position READ position NOTIFY positionChanged)
    Q_PROPERTY(int duration READ duration NOTIFY durationChanged)
    Q_PROPERTY(double progress READ progress NOTIFY positionChanged)
    Q_PROPERTY(QString positionText READ positionText NOTIFY positionChanged)
    Q_PROPERTY(QString durationText READ durationText NOTIFY durationChanged)
    Q_PROPERTY(bool shuffle READ shuffle NOTIFY shuffleChanged)
    Q_PROPERTY(int repeatMode READ repeatMode NOTIFY repeatModeChanged)
    Q_PROPERTY(QVariantList queue READ queue NOTIFY queueChanged)
    Q_PROPERTY(int queueIndex READ queueIndex NOTIFY currentChanged)
    Q_PROPERTY(QVariantList favorites READ favorites NOTIFY favoritesChanged)
    Q_PROPERTY(bool currentFavorite READ currentFavorite NOTIFY favoritesChanged)
    Q_PROPERTY(bool spectrumReady READ spectrumReady NOTIFY spectrumChanged)
    // true when the current format can be analysed (MP3/FLAC); otherwise the UI shows "unavailable"
    Q_PROPERTY(bool spectrumSupported READ spectrumSupported NOTIFY currentChanged)
    Q_PROPERTY(QVariantList recent READ recent NOTIFY recentChanged)
    // Equalizer: BB10 MediaPlayer only offers system presets (no per-band gains).
    // eqPreset = index into eqNames (0 = off)
    Q_PROPERTY(int eqPreset READ eqPreset NOTIFY eqChanged)
    Q_PROPERTY(QStringList eqNames READ eqNames CONSTANT)
    // 24 live spectrum levels (0..255) refreshed by a timer ONLY while the app is minimised,
    // for the Active Frame (cover) visualizer; empty otherwise
    Q_PROPERTY(QVariantList coverLevels READ coverLevels NOTIFY coverLevelsChanged)
    // false while minimised, screen off or locked: in-app animations (spectrum) stop then
    Q_PROPERTY(bool foreground READ foreground NOTIFY foregroundChanged)
    // sleep timer: sleepMode 0 off, -1 stop after this track, >0 minutes; sleepText "12:34"
    Q_PROPERTY(int sleepMode READ sleepMode NOTIFY sleepChanged)
    Q_PROPERTY(int sleepLeft READ sleepLeft NOTIFY sleepChanged)
    Q_PROPERTY(QString sleepText READ sleepText NOTIFY sleepChanged)

public:
    explicit Player(QObject *parent = 0);

    QVariantMap current() const;
    bool hasCurrent() const { return m_index >= 0 && m_index < m_queue.size(); }
    bool playing() const { return m_playing; }
    int position() const { return m_position; }
    int duration() const { return m_duration; }
    double progress() const { return m_duration > 0 ? double(m_position) / m_duration : 0.0; }
    QString positionText() const;
    QString durationText() const;
    bool shuffle() const { return m_shuffle; }
    int repeatMode() const { return m_repeat; }
    QVariantList queue() const { return m_queue; }
    int queueIndex() const { return m_index; }
    QVariantList favorites() const;
    bool currentFavorite() const;
    bool spectrumReady() const { return !m_spec.isEmpty(); }
    bool spectrumSupported() const;
    QVariantList recent() const;
    int eqPreset() const { return m_eq; }
    QVariantList coverLevels() const { return m_coverLevels; }
    QStringList eqNames() const;
    Q_INVOKABLE void setEqPreset(int index);
    bool foreground() const { return m_foreground; }
    int sleepMode() const { return m_sleepMode; }
    int sleepLeft() const;
    QString sleepText() const;
    Q_INVOKABLE void setSleepTimer(int minutes);

    Q_INVOKABLE void playTracks(const QVariantList &tracks, int index);
    Q_INVOKABLE void shuffleTracks(const QVariantList &tracks);
    Q_INVOKABLE void enqueue(const QVariantMap &track);
    Q_INVOKABLE void playNext(const QVariantMap &track);
    Q_INVOKABLE void playAt(int queueIndex);
    Q_INVOKABLE void toggle();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void seekFraction(double f);
    Q_INVOKABLE void toggleShuffle();
    Q_INVOKABLE void cycleRepeat();
    Q_INVOKABLE bool isFavorite(const QString &path) const;
    Q_INVOKABLE void toggleFavorite(const QString &path);
    Q_INVOKABLE bool isCurrent(const QString &path) const;
    // 24 band levels (0..255) of the real audio at the current playback position; empty if not analysed
    Q_INVOKABLE QVariantList spectrumNow() const;
    Q_INVOKABLE void removeFromQueue(int queueIndex);
    Q_INVOKABLE void clearQueue();   // keeps the current track
    Q_INVOKABLE QVariant setting(const QString &key, const QVariant &def) const;
    Q_INVOKABLE void setSetting(const QString &key, const QVariant &value);

Q_SIGNALS:
    void currentChanged();
    void playingChanged();
    void positionChanged();
    void durationChanged();
    void shuffleChanged();
    void repeatModeChanged();
    void queueChanged();
    void favoritesChanged();
    void errorMessage(const QString &message);
    void spectrumChanged();
    void recentChanged();
    void eqChanged();
    void coverLevelsChanged();
    void foregroundChanged();
    void sleepChanged();

private Q_SLOTS:
    void onPosition(unsigned int pos);
    void onDuration(unsigned int dur);
    void onState(bb::multimedia::MediaState::Type state);
    void onCompleted();
    void onPlay();
    void onPause();
    void onNext();
    void onPrevious();
    void onAnalyzed(const QString &path, const QByteArray &data);
    void onNpAcquired();
    void onNpRevoked();
    void onThumbnail();
    void onFullscreen();
    void onCoverTick();
    void onInvisible();
    void onSleepTick();

private:
    void load(int index, bool autoplay);
    int nextIndex(bool userAction) const;
    void buildOrder();
    void updateNowPlaying();
    QUrl nowPlayingIcon(const QVariantMap &t);
    void saveSettings() const;

    bb::multimedia::MediaPlayer *m_player;
    bb::multimedia::NowPlayingConnection *m_np;
    QVariantList m_queue;
    QList<int> m_order;     // play order (shuffled or linear), values = queue indices
    int m_index;            // queue index of current track
    bool m_playing;
    int m_position;
    int m_duration;
    bool m_shuffle;
    int m_repeat;           // 0 off, 1 all, 2 one
    QStringList m_favorites;
    QStringList m_recent;     // recently played paths, newest first
    Spectrum *m_spectrum;
    HubNowPlaying *m_hub;   // "Đang phát: <title>" item in the BlackBerry Hub
    QByteArray m_spec;      // frames * Spectrum::BANDS levels for the current track
    QString m_specPath;
    QElapsedTimer m_posClock; // time since the last position update (for smooth interpolation)
    int m_npIconFlip;         // alternates the shared cover file name so the system reloads it
    int m_eq;                 // index into eqNames()
    void applyEq();
    void updateCoverTimer();
    QTimer *m_coverTimer;
    bool m_minimised;
    QVariantList m_coverLevels;
    void setForeground(bool fg);
    bool m_foreground;
    QTimer *m_sleepTimer;
    int m_sleepMode;
    QDateTime m_sleepEnd;
};

#endif
