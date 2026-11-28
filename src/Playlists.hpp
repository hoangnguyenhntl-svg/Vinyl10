#ifndef PLAYLISTS_HPP
#define PLAYLISTS_HPP

#include <QObject>
#include <QVariant>
#include <QStringList>

// User playlists, stored in QSettings ("playlists/order" + "playlists/items").
// Each playlist is an ordered list of file paths; the UI resolves them with library.tracksByPaths().
class Playlists : public QObject
{
    Q_OBJECT
    // [{name, count, first}] in creation order
    Q_PROPERTY(QVariantList all READ all NOTIFY changed)
    Q_PROPERTY(int count READ count NOTIFY changed)

public:
    explicit Playlists(QObject *parent = 0);

    QVariantList all() const;
    int count() const { return m_order.size(); }

    Q_INVOKABLE bool create(const QString &name);
    Q_INVOKABLE void remove(const QString &name);
    Q_INVOKABLE bool rename(const QString &from, const QString &to);
    Q_INVOKABLE bool add(const QString &name, const QString &path);
    Q_INVOKABLE void removeTrack(const QString &name, const QString &path);
    Q_INVOKABLE QVariantList paths(const QString &name) const;
    Q_INVOKABLE bool exists(const QString &name) const { return m_items.contains(name.trimmed()); }

Q_SIGNALS:
    void changed();

private:
    void save();
    QStringList m_order;
    QVariantMap m_items;   // name -> QStringList of paths
};

#endif
