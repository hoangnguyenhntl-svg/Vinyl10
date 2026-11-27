#ifndef HUBNOWPLAYING_HPP
#define HUBNOWPLAYING_HPP

#include <QObject>
#include <QString>

// Shows one "Đang phát: <title>" item in the BlackBerry Hub (UDS API) while a track is loaded.
// Modeled on Zalo10's HubIntegration (same mime/uris/invoke-target setup that works on 10.3).
// Hub is optional: every failure just logs "[Hub] ..." and the player keeps working.
class HubNowPlaying : public QObject
{
    Q_OBJECT
public:
    explicit HubNowPlaying(QObject *parent = 0);
    ~HubNowPlaying();

    // newTrack = true moves the item to the top of the Hub (new timestamp)
    void update(const QString &title, const QString &artist, bool playing, bool newTrack);

public Q_SLOTS:
    void clear();

private:
    bool init();
    void *m_handle;
    bool m_ready;
    bool m_tried;
    bool m_hasItem;
    qint64 m_timestamp;
};

#endif
