#ifndef LIBRARY_HPP
#define LIBRARY_HPP

#include <QObject>
#include <QVariant>
#include <QStringList>
#include <QFutureWatcher>
#include <QList>

typedef QList<QVariantMap> TrackList;

class Library : public QObject
{
    Q_OBJECT
    Q_PROPERTY(bool scanning READ scanning NOTIFY scanningChanged)
    Q_PROPERTY(int trackCount READ trackCount NOTIFY libraryChanged)
    Q_PROPERTY(int albumCount READ albumCount NOTIFY libraryChanged)
    Q_PROPERTY(int artistCount READ artistCount NOTIFY libraryChanged)
    Q_PROPERTY(int folderCount READ folderCount NOTIFY libraryChanged)

public:
    explicit Library(QObject *parent = 0);
    ~Library();

    bool scanning() const { return m_scanning; }
    int trackCount() const { return m_tracks.size(); }
    int albumCount() const { return m_albumOrder.size(); }
    int artistCount() const { return m_artistOrder.size(); }
    int folderCount() const { return m_folderOrder.size(); }

    Q_INVOKABLE void rescan();
    Q_INVOKABLE QVariantList albums() const;
    Q_INVOKABLE QVariantList artists() const;
    Q_INVOKABLE QVariantList tracks(const QString &filter) const;
    Q_INVOKABLE QVariantMap album(const QString &key) const;
    Q_INVOKABLE QVariantList albumTracks(const QString &key) const;
    Q_INVOKABLE QVariantMap artist(const QString &name) const;
    Q_INVOKABLE QVariantList artistTracks(const QString &name) const;
    Q_INVOKABLE QVariantList tracksByPaths(const QVariantList &paths) const;
    Q_INVOKABLE QVariantList folders() const;
    Q_INVOKABLE QVariantList folderTracks(const QString &dir) const;
    // lower case, Vietnamese accents removed (đ -> d): used for search
    static QString fold(const QString &s);
    Q_INVOKABLE QString formatDuration(qint64 ms) const;

    static QString dataDir();

Q_SIGNALS:
    void scanningChanged();
    void libraryChanged();

private Q_SLOTS:
    void onScanFinished();

private:
    void loadCache();
    void saveCache() const;
    void rebuild();
    QVariantMap decorate(const QVariantMap &raw) const;

    bool m_scanning;
    TrackList m_tracks;                       // raw entries
    QVariantList m_decorated;                 // decorated tracks, sorted
    QMap<QString, QVariantMap> m_albums;      // key -> album info
    QStringList m_albumOrder;
    QMap<QString, QVariantMap> m_artists;     // lower name -> artist info
    QStringList m_artistOrder;
    QMap<QString, QVariantMap> m_folders;     // dir -> folder info
    QStringList m_folderOrder;
    QFutureWatcher<TrackList> m_watcher;
};

#endif
