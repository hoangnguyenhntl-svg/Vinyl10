#include "Player.hpp"
#include "Spectrum.hpp"
#include "HubNowPlaying.hpp"

#include <bb/multimedia/MediaPlayer>
#include <bb/multimedia/NowPlayingConnection>
#include <bb/multimedia/MetaData>
#include <QSettings>
#include <QUrl>
#include <QtGlobal>
#include <QDateTime>
#include <QDir>
#include <QFile>
#include <QStringList>
#include <QDebug>
#include <bb/multimedia/OverlayStyle>
#include <bb/multimedia/EqualizerPreset>
#include <bb/cascades/Application>

using namespace bb::multimedia;

namespace {
QString fmt(int ms)
{
    if (ms <= 0) return QString::fromLatin1("0:00");
    int s = ms / 1000;
    return QString("%1:%2").arg(s / 60).arg(s % 60, 2, 10, QChar('0'));
}
}

Player::Player(QObject *parent)
    : QObject(parent)
    , m_player(new MediaPlayer(this))
    , m_np(new NowPlayingConnection("vinyl_player", this))
    , m_index(-1)
    , m_playing(false)
    , m_position(0)
    , m_duration(0)
    , m_shuffle(false)
    , m_repeat(0)
    , m_spectrum(new Spectrum(this))
    , m_hub(new HubNowPlaying(this))
    , m_npIconFlip(0)
    , m_eq(0)
    , m_coverTimer(new QTimer(this))
    , m_minimised(false)
    , m_foreground(true)
    , m_sleepTimer(new QTimer(this))
    , m_sleepMode(0)
{
    m_posClock.start();
    connect(m_spectrum, SIGNAL(analyzed(QString, QByteArray)), this, SLOT(onAnalyzed(QString, QByteArray)));
    qsrand(QDateTime::currentDateTime().toTime_t());
    QSettings s;
    m_shuffle = s.value("shuffle", false).toBool();
    m_repeat = s.value("repeat", 0).toInt();
    m_favorites = s.value("favorites").toStringList();
    m_recent = s.value("recent").toStringList();
    m_eq = s.value("eq", 0).toInt();
    if (m_eq < 0 || m_eq >= eqNames().size()) m_eq = 0;

    m_player->setStatusInterval(250);
    applyEq();

    // Active Frame visualizer: levels are pushed only while the app is shown as a frame
    m_coverTimer->setInterval(125);
    connect(m_coverTimer, SIGNAL(timeout()), this, SLOT(onCoverTick()));
    if (bb::cascades::Application::instance()) {
        connect(bb::cascades::Application::instance(), SIGNAL(thumbnail()), this, SLOT(onThumbnail()));
        connect(bb::cascades::Application::instance(), SIGNAL(fullscreen()), this, SLOT(onFullscreen()));
        connect(bb::cascades::Application::instance(), SIGNAL(invisible()), this, SLOT(onInvisible()));
    }
    // sleep timer: 1 s tick only while a timer is set
    m_sleepTimer->setInterval(1000);
    connect(m_sleepTimer, SIGNAL(timeout()), this, SLOT(onSleepTick()));
    connect(this, SIGNAL(playingChanged()), this, SLOT(onThumbnail()));
    connect(this, SIGNAL(spectrumChanged()), this, SLOT(onThumbnail()));

    connect(m_player, SIGNAL(positionChanged(unsigned int)), this, SLOT(onPosition(unsigned int)));
    connect(m_player, SIGNAL(durationChanged(unsigned int)), this, SLOT(onDuration(unsigned int)));
    connect(m_player, SIGNAL(mediaStateChanged(bb::multimedia::MediaState::Type)),
            this, SLOT(onState(bb::multimedia::MediaState::Type)));
    connect(m_player, SIGNAL(playbackCompleted()), this, SLOT(onCompleted()));

    connect(m_np, SIGNAL(play()), this, SLOT(onPlay()));
    connect(m_np, SIGNAL(pause()), this, SLOT(onPause()));
    connect(m_np, SIGNAL(next()), this, SLOT(onNext()));
    connect(m_np, SIGNAL(previous()), this, SLOT(onPrevious()));
    // acquire() is asynchronous: metadata sent before acquired() can be dropped, so resend it then
    connect(m_np, SIGNAL(acquired()), this, SLOT(onNpAcquired()));
    connect(m_np, SIGNAL(revoked()), this, SLOT(onNpRevoked()));
}

QVariantMap Player::current() const
{
    return hasCurrent() ? m_queue.at(m_index).toMap() : QVariantMap();
}

QString Player::positionText() const { return fmt(m_position); }
QString Player::durationText() const { return fmt(m_duration); }

QVariantList Player::favorites() const
{
    QVariantList l;
    foreach (const QString &p, m_favorites) l << p;
    return l;
}

bool Player::currentFavorite() const
{
    return hasCurrent() && m_favorites.contains(current().value("path").toString());
}

bool Player::isFavorite(const QString &path) const { return m_favorites.contains(path); }
bool Player::isCurrent(const QString &path) const { return hasCurrent() && current().value("path").toString() == path; }

void Player::toggleFavorite(const QString &path)
{
    if (path.isEmpty()) return;
    if (m_favorites.contains(path)) m_favorites.removeAll(path);
    else m_favorites.prepend(path);
    saveSettings();
    emit favoritesChanged();
}

void Player::saveSettings() const
{
    QSettings s;
    s.setValue("shuffle", m_shuffle);
    s.setValue("repeat", m_repeat);
    s.setValue("favorites", m_favorites);
}

void Player::buildOrder()
{
    m_order.clear();
    for (int i = 0; i < m_queue.size(); ++i) m_order << i;
    if (m_shuffle) {
        for (int i = m_order.size() - 1; i > 0; --i) m_order.swap(i, qrand() % (i + 1));
        // current track goes first so shuffle continues from it
        int at = m_order.indexOf(m_index);
        if (at > 0) m_order.move(at, 0);
    }
}

void Player::playTracks(const QVariantList &tracks, int index)
{
    if (tracks.isEmpty()) return;
    m_queue = tracks;
    m_index = qBound(0, index, tracks.size() - 1);
    buildOrder();
    emit queueChanged();
    load(m_index, true);
}

void Player::shuffleTracks(const QVariantList &tracks)
{
    if (tracks.isEmpty()) return;
    if (!m_shuffle) { m_shuffle = true; saveSettings(); emit shuffleChanged(); }
    m_queue = tracks;
    m_index = qrand() % tracks.size();
    buildOrder();
    emit queueChanged();
    load(m_index, true);
}

void Player::enqueue(const QVariantMap &track)
{
    m_queue << track;
    m_order << m_queue.size() - 1;
    emit queueChanged();
    if (!hasCurrent()) { m_index = 0; load(0, true); }
}

void Player::playNext(const QVariantMap &track)
{
    if (!hasCurrent()) { enqueue(track); return; }
    m_queue.insert(m_index + 1, track);
    for (int i = 0; i < m_order.size(); ++i) if (m_order[i] > m_index) m_order[i]++;
    m_order.insert(m_order.indexOf(m_index) + 1, m_index + 1);
    emit queueChanged();
}

void Player::playAt(int queueIndex)
{
    if (queueIndex < 0 || queueIndex >= m_queue.size()) return;
    load(queueIndex, true);
}

void Player::load(int index, bool autoplay)
{
    m_index = index;
    const QVariantMap t = current();
    m_player->stop();
    m_player->setSourceUrl(QUrl::fromLocalFile(t.value("path").toString()));
    m_position = 0;
    m_posClock.restart();
    m_duration = t.value("duration").toInt();
    m_spec.clear();
    m_specPath = t.value("path").toString();
    m_recent.removeAll(m_specPath);
    m_recent.prepend(m_specPath);
    while (m_recent.size() > 30) m_recent.removeLast();
    { QSettings s; s.setValue("recent", m_recent); }
    emit recentChanged();
    emit spectrumChanged();
    if (Spectrum::canAnalyze(m_specPath)) m_spectrum->analyze(m_specPath);
    else m_spectrum->cancel();
    emit currentChanged();
    emit positionChanged();
    emit durationChanged();
    emit favoritesChanged();
    if (autoplay) {
        if (!m_np->isAcquired()) { qDebug() << "[NowPlaying] acquire()"; m_np->acquire(); }
        MediaError::Type e = m_player->play();
        if (e != MediaError::None)
            emit errorMessage(QString::fromUtf8("Không phát được: %1").arg(t.value("title").toString()));
    }
    updateNowPlaying();
    m_hub->update(t.value("title").toString(), t.value("artist").toString(), autoplay, true);
}

void Player::updateNowPlaying()
{
    const QVariantMap t = current();
    QVariantMap md;
    md[MetaData::Title] = t.value("title");
    md[MetaData::Artist] = t.value("artist");
    md[MetaData::Album] = t.value("album");
    m_np->setMetaData(md);
    qDebug() << "[NowPlaying] update title=" << t.value("title").toString() << "acquired=" << m_np->isAcquired();
    const QUrl icon = nowPlayingIcon(t);
    m_np->setIconUrl(icon);
    qDebug() << "[NowPlaying] icon" << icon.toString() << "exists=" << QFile::exists(icon.toLocalFile());
    m_np->setOverlayStyle(OverlayStyle::Fancy);
    m_np->setDuration(m_duration);
    m_np->setPosition(m_position);
    m_np->setNextEnabled(m_queue.size() > 1);
    m_np->setPreviousEnabled(true);
}

int Player::nextIndex(bool userAction) const
{
    if (m_queue.isEmpty()) return -1;
    if (m_repeat == 2 && !userAction) return m_index;
    int pos = m_order.indexOf(m_index);
    if (pos + 1 < m_order.size()) return m_order.at(pos + 1);
    if (m_repeat == 1 || userAction) return m_order.first();
    return -1;
}

void Player::toggle()
{
    if (!hasCurrent()) return;
    if (m_playing) m_player->pause();
    else {
        if (!m_np->isAcquired()) { qDebug() << "[NowPlaying] acquire()"; m_np->acquire(); }
        m_player->play();
    }
}

void Player::next()
{
    int n = nextIndex(true);
    if (n >= 0) load(n, true);
}

void Player::previous()
{
    if (!hasCurrent()) return;
    if (m_position > 3000) { m_player->seekTime(0); return; }
    int pos = m_order.indexOf(m_index);
    int p = pos > 0 ? m_order.at(pos - 1) : (m_repeat == 1 ? m_order.last() : m_index);
    load(p, true);
}

void Player::seekFraction(double f)
{
    if (!hasCurrent() || m_duration <= 0) return;
    unsigned int ms = (unsigned int)(qBound(0.0, f, 1.0) * m_duration);
    m_player->seekTime(ms);
    m_position = ms;
    m_posClock.restart();
    emit positionChanged();
}

void Player::toggleShuffle()
{
    m_shuffle = !m_shuffle;
    buildOrder();
    saveSettings();
    emit shuffleChanged();
}

void Player::cycleRepeat()
{
    m_repeat = (m_repeat + 1) % 3;
    saveSettings();
    emit repeatModeChanged();
}

void Player::onPosition(unsigned int pos)
{
    m_position = int(pos);
    m_posClock.restart();
    m_np->setPosition(pos);
    emit positionChanged();
}

void Player::onDuration(unsigned int dur)
{
    if (dur == 0) return;
    m_duration = int(dur);
    m_np->setDuration(dur);
    emit durationChanged();
}

void Player::onState(MediaState::Type state)
{
    bool p = state == MediaState::Started;
    m_np->setMediaState(state);
    qDebug() << "[NowPlaying] media state" << int(state) << "acquired=" << m_np->isAcquired();
    m_posClock.restart();
    if (p != m_playing) {
        m_playing = p;
        emit playingChanged();
        if (hasCurrent()) {
            const QVariantMap t = current();
            m_hub->update(t.value("title").toString(), t.value("artist").toString(), p, false);
        }
    }
}

void Player::onCompleted()
{
    int n = nextIndex(false);
    if (m_sleepMode == -1) {
        // "stop after this track": move to the next one but do not start it
        qDebug() << "[Sleep] end of track -> stop";
        setSleepTimer(0);
        if (n >= 0) load(n, false);
        else { m_player->stop(); m_position = 0; emit positionChanged(); }
        return;
    }
    if (n >= 0) load(n, true);
    else {
        m_player->stop();
        m_position = 0;
        emit positionChanged();
    }
}

void Player::onPlay() { if (hasCurrent()) m_player->play(); }
void Player::onPause() { m_player->pause(); }
void Player::onNext() { next(); }
void Player::onPrevious() { previous(); }

void Player::onAnalyzed(const QString &path, const QByteArray &data)
{
    if (path != m_specPath) return;     // finished for a track we already left
    m_spec = data;
    emit spectrumChanged();
}

QVariantList Player::spectrumNow() const
{
    QVariantList out;
    const int frames = m_spec.size() / Spectrum::BANDS;
    if (frames <= 0) return out;
    qint64 pos = m_position;
    if (m_playing) pos += qMin<qint64>(m_posClock.elapsed(), 500);
    int fr = qBound(0, int(pos * Spectrum::FPS / 1000), frames - 1);
    const uchar *p = reinterpret_cast<const uchar *>(m_spec.constData()) + fr * Spectrum::BANDS;
    for (int b = 0; b < Spectrum::BANDS; ++b) out << int(p[b]);
    return out;
}
void Player::onNpAcquired()
{
    qDebug() << "[NowPlaying] acquired";
    if (!hasCurrent()) return;
    updateNowPlaying();
    m_np->setMediaState(m_playing ? MediaState::Started : MediaState::Paused);
}

void Player::onNpRevoked()
{
    qDebug() << "[NowPlaying] revoked (another app took the media controls)";
}

// The lock-screen / volume overlay is drawn by a system service that cannot read this app's
// sandbox, so the cover is copied to the shared folder (access_shared). Falls back to the
// public Hub icon of the app.
QUrl Player::nowPlayingIcon(const QVariantMap &t)
{
    const QString shared = QString::fromLatin1("/accounts/1000/shared/misc");
    const QString src = QUrl(t.value("cover").toString()).toLocalFile();
    if (!src.isEmpty() && QFile::exists(src) && QDir(shared).exists()) {
        m_npIconFlip = 1 - m_npIconFlip;
        const QString dst = shared + QString::fromLatin1("/.vinyl_np_%1.png").arg(m_npIconFlip);
        QFile::remove(dst);
        if (QFile::copy(src, dst)) return QUrl::fromLocalFile(dst);
        qWarning() << "[NowPlaying] cover copy failed" << dst;
    }
    QStringList parts = QDir::homePath().split(QLatin1Char('/'), QString::SkipEmptyParts);
    QString appId = parts.size() >= 2 ? parts.at(parts.size() - 2) : QString();
    return QUrl::fromLocalFile(QString::fromLatin1("/apps/%1/public/res_hub/ic_hub.png").arg(appId));
}
bool Player::spectrumSupported() const
{
    return hasCurrent() && Spectrum::canAnalyze(current().value("path").toString());
}

QVariantList Player::recent() const
{
    QVariantList l;
    foreach (const QString &p, m_recent) l << p;
    return l;
}

void Player::removeFromQueue(int i)
{
    if (i < 0 || i >= m_queue.size() || i == m_index) return;
    m_queue.removeAt(i);
    m_order.removeAll(i);
    for (int k = 0; k < m_order.size(); ++k) if (m_order[k] > i) m_order[k]--;
    if (i < m_index) m_index--;
    emit queueChanged();
    emit currentChanged();
}

void Player::clearQueue()
{
    if (!hasCurrent()) { m_queue.clear(); m_order.clear(); m_index = -1; emit queueChanged(); emit currentChanged(); return; }
    const QVariant cur = m_queue.at(m_index);
    m_queue.clear();
    m_queue << cur;
    m_index = 0;
    buildOrder();
    emit queueChanged();
    emit currentChanged();
}

QVariant Player::setting(const QString &key, const QVariant &def) const
{
    QSettings s;
    return s.value("ui/" + key, def);
}

void Player::setSetting(const QString &key, const QVariant &value)
{
    QSettings s;
    s.setValue("ui/" + key, value);
}
// ---------------- equalizer (system presets) ----------------
namespace {
struct EqEntry { EqualizerPreset::Type type; const char *name; };
const EqEntry kEq[] = {
    { EqualizerPreset::Off, "Tắt (Flat)" },
    { EqualizerPreset::Rock, "Rock" },
    { EqualizerPreset::Jazz, "Jazz" },
    { EqualizerPreset::Dance, "Dance" },
    { EqualizerPreset::Electronic, "Electronic" },
    { EqualizerPreset::HipHop, "Hip-Hop" },
    { EqualizerPreset::Acoustic, "Acoustic" },
    { EqualizerPreset::Piano, "Piano" },
    { EqualizerPreset::Lounge, "Lounge" },
    { EqualizerPreset::BassBoost, "Tăng bass" },
    { EqualizerPreset::BassLower, "Giảm bass" },
    { EqualizerPreset::TrebleBoost, "Tăng treble" },
    { EqualizerPreset::TrebleLower, "Giảm treble" },
    { EqualizerPreset::SpokenWord, "Giọng nói" },
    { EqualizerPreset::Airplane, "Máy bay" }
};
const int kEqCount = int(sizeof(kEq) / sizeof(kEq[0]));
}

QStringList Player::eqNames() const
{
    QStringList l;
    for (int i = 0; i < kEqCount; ++i) l << QString::fromUtf8(kEq[i].name);
    return l;
}

void Player::applyEq()
{
    if (m_eq < 0 || m_eq >= kEqCount) m_eq = 0;
    m_player->setEqualizerPreset(kEq[m_eq].type);
    qDebug() << "[EQ] preset" << m_eq << kEq[m_eq].name << "->" << int(m_player->equalizerPreset());
}

void Player::setEqPreset(int index)
{
    if (index < 0 || index >= kEqCount || index == m_eq) return;
    m_eq = index;
    applyEq();
    QSettings s;
    s.setValue("eq", m_eq);
    emit eqChanged();
}
// ---------------- Active Frame visualizer ----------------
void Player::onThumbnail()
{
    // also called on play/pause and spectrum changes: only flips to "minimised" for the real signal
    if (sender() == bb::cascades::Application::instance()) {
        m_minimised = true;
        setForeground(false);
    }
    updateCoverTimer();
}

void Player::onFullscreen()
{
    m_minimised = false;
    setForeground(true);
    updateCoverTimer();
}

void Player::onInvisible()
{
    // screen off / locked / covered: nothing on screen needs the spectrum
    m_minimised = false;
    setForeground(false);
    updateCoverTimer();
}

void Player::setForeground(bool fg)
{
    if (m_foreground == fg) return;
    m_foreground = fg;
    qDebug() << "[App] foreground" << fg;
    emit foregroundChanged();
}

// ---- sleep timer: minutes > 0 = pause after that time, -1 = stop after this track, 0 = off
void Player::setSleepTimer(int minutes)
{
    if (minutes > 0) {
        m_sleepMode = minutes;
        m_sleepEnd = QDateTime::currentDateTime().addSecs(minutes * 60);
        m_sleepTimer->start();
    } else {
        m_sleepMode = minutes < 0 ? -1 : 0;
        m_sleepTimer->stop();
    }
    qDebug() << "[Sleep] set" << m_sleepMode;
    emit sleepChanged();
}

int Player::sleepLeft() const
{
    if (m_sleepMode == 0) return 0;
    if (m_sleepMode < 0) return -1;
    int s = QDateTime::currentDateTime().secsTo(m_sleepEnd);
    return s > 0 ? s : 1;
}

QString Player::sleepText() const
{
    if (m_sleepMode == 0) return QString();
    if (m_sleepMode < 0) return QString::fromUtf8("Dừng sau bài này");
    int s = sleepLeft();
    return QString("%1:%2").arg(s / 60).arg(s % 60, 2, 10, QChar('0'));
}

void Player::onSleepTick()
{
    if (m_sleepMode <= 0) { m_sleepTimer->stop(); return; }
    if (QDateTime::currentDateTime() >= m_sleepEnd) {
        qDebug() << "[Sleep] time up -> pause";
        if (m_playing) m_player->pause();
        setSleepTimer(0);
        return;
    }
    emit sleepChanged();
}

void Player::updateCoverTimer()
{
    const bool run = m_minimised && m_playing && !m_spec.isEmpty();
    if (run && !m_coverTimer->isActive()) {
        m_coverTimer->start();
        qDebug() << "[Cover] visualizer on";
    } else if (!run && m_coverTimer->isActive()) {
        m_coverTimer->stop();
        m_coverLevels.clear();
        emit coverLevelsChanged();
        qDebug() << "[Cover] visualizer off";
    }
}

void Player::onCoverTick()
{
    m_coverLevels = spectrumNow();
    emit coverLevelsChanged();
}