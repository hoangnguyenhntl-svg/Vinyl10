#include "Playlists.hpp"

#include <QSettings>

Playlists::Playlists(QObject *parent)
    : QObject(parent)
{
    QSettings s;
    m_order = s.value("playlists/order").toStringList();
    m_items = s.value("playlists/items").toMap();
    // drop names without data (and data without names)
    QStringList ok;
    foreach (const QString &n, m_order)
        if (m_items.contains(n) && !ok.contains(n)) ok << n;
    m_order = ok;
}

void Playlists::save()
{
    QSettings s;
    s.setValue("playlists/order", m_order);
    s.setValue("playlists/items", m_items);
    emit changed();
}

QVariantList Playlists::all() const
{
    QVariantList out;
    foreach (const QString &n, m_order) {
        const QStringList p = m_items.value(n).toStringList();
        QVariantMap m;
        m["name"] = n;
        m["count"] = p.size();
        m["first"] = p.isEmpty() ? QString() : p.first();
        out << m;
    }
    return out;
}

bool Playlists::create(const QString &name)
{
    const QString n = name.trimmed();
    if (n.isEmpty() || m_items.contains(n)) return false;
    m_order << n;
    m_items.insert(n, QStringList());
    save();
    return true;
}

void Playlists::remove(const QString &name)
{
    if (!m_items.contains(name)) return;
    m_items.remove(name);
    m_order.removeAll(name);
    save();
}

bool Playlists::rename(const QString &from, const QString &to)
{
    const QString n = to.trimmed();
    if (!m_items.contains(from) || n.isEmpty() || m_items.contains(n)) return false;
    m_items.insert(n, m_items.take(from));
    m_order[m_order.indexOf(from)] = n;
    save();
    return true;
}

bool Playlists::add(const QString &name, const QString &path)
{
    if (!m_items.contains(name) || path.isEmpty()) return false;
    QStringList p = m_items.value(name).toStringList();
    if (p.contains(path)) return false;
    p << path;
    m_items.insert(name, p);
    save();
    return true;
}

void Playlists::removeTrack(const QString &name, const QString &path)
{
    if (!m_items.contains(name)) return;
    QStringList p = m_items.value(name).toStringList();
    p.removeAll(path);
    m_items.insert(name, p);
    save();
}

QVariantList Playlists::paths(const QString &name) const
{
    QVariantList out;
    foreach (const QString &p, m_items.value(name).toStringList()) out << p;
    return out;
}
