#include "HubNowPlaying.hpp"

#include <bb/pim/unified/unified_data_source.h>

#include <QCoreApplication>
#include <QDateTime>
#include <QDebug>
#include <QDir>
#include <QStringList>
#include <QSettings>

namespace {
// Must match bar-descriptor.xml (<invoke-target id>, <mime-type>, pim: uris, res_hub asset).
const char *HUB_SERVICE_URL   = "com.vinyl.player10.hub";
const char *HUB_INVOKE_TARGET = "com.vinyl.player10.invoke";
const char *HUB_MIME_TYPE     = "application/vnd.vinyl10.hub.nowplaying";
const char *HUB_ICON_FILE     = "ic_hub.png";
const char *HUB_ITEM_ICON     = "ic_hub_item.png";
const char *ITEM_ID           = "nowplaying";
const long long ACCOUNT_ID    = 717171001LL;
const long long CATEGORY_ID   = 1;
const unsigned int CONTEXT_STATE = 0x01;

// "/accounts/1000/appdata/<app-id>/data" -> /apps/<app-id>/public/res_hub/
QString publicAssetPath()
{
    QStringList parts = QDir::homePath().split(QLatin1Char('/'), QString::SkipEmptyParts);
    QString appId;
    if (parts.size() >= 2 && parts.last() == QLatin1String("data")) appId = parts.at(parts.size() - 2);
    return QString("/apps/%1/public/res_hub/").arg(appId);
}

uds_context_t ctx(void *h) { return static_cast<uds_context_t>(h); }
}

HubNowPlaying::HubNowPlaying(QObject *parent)
    : QObject(parent)
    , m_handle(0)
    , m_ready(false)
    , m_tried(false)
    , m_hasItem(false)
    , m_timestamp(0)
{
    if (QCoreApplication::instance())
        connect(QCoreApplication::instance(), SIGNAL(aboutToQuit()), this, SLOT(clear()));
}

HubNowPlaying::~HubNowPlaying()
{
    clear();
    if (m_handle) {
        uds_context_t h = ctx(m_handle);
        uds_close(&h);
        m_handle = 0;
    }
}

bool HubNowPlaying::init()
{
    if (m_ready) return true;
    if (m_tried) return false;
    m_tried = true;

    uds_context_t handle = 0;
    int rc = uds_init(&handle, false);
    if (rc != UDS_SUCCESS || !handle) {
        qWarning() << "[Hub] init failed rc=" << rc;
        return false;
    }
    m_handle = handle;

    const QByteArray assets = publicAssetPath().toUtf8();
    rc = uds_register_client(ctx(m_handle), HUB_SERVICE_URL, "", assets.constData());
    if (rc != UDS_SUCCESS) {
        qWarning() << "[Hub] register client failed rc=" << rc;
        uds_close(&handle);
        m_handle = 0;
        return false;
    }
    qDebug() << "[Hub] service status=" << uds_get_service_status(ctx(m_handle)) << "assets=" << assets;

    // fresh account every start: drops a stale "now playing" item left by a crash
    uds_account_removed(ctx(m_handle), ACCOUNT_ID);
    uds_account_data_t *account = uds_account_data_create();
    uds_account_data_set_id(account, ACCOUNT_ID);
    uds_account_data_set_name(account, "ONYX Music");
    uds_account_data_set_description(account, "");
    uds_account_data_set_icon(account, HUB_ICON_FILE);
    uds_account_data_set_target_name(account, HUB_INVOKE_TARGET);
    uds_account_data_set_supports_compose(account, false);
    uds_account_data_set_type(account, UDS_ACCOUNT_TYPE_IM);
    rc = uds_account_added(ctx(m_handle), account);
    uds_account_data_destroy(account);
    qDebug() << "[Hub] account add rc=" << rc;
    if (rc != UDS_SUCCESS) return false;

    uds_category_data_t *category = uds_category_data_create();
    uds_category_data_set_id(category, CATEGORY_ID);
    uds_category_data_set_account_id(category, ACCOUNT_ID);
    uds_category_data_set_name(category, "ONYX Music");
    rc = uds_category_added(ctx(m_handle), category);
    if (rc != UDS_SUCCESS) rc = uds_category_updated(ctx(m_handle), category);
    uds_category_data_destroy(category);
    qDebug() << "[Hub] category rc=" << rc;

    // tap / long-press "Mở Vinyl" -> brings the player to the front
    uds_item_action_data_t *a = uds_item_action_data_create();
    uds_item_action_data_set_action(a, "bb.action.OPEN");
    uds_item_action_data_set_target(a, HUB_INVOKE_TARGET);
    uds_item_action_data_set_type(a, "application");
    uds_item_action_data_set_title(a, "Mở ONYX Music");
    uds_item_action_data_set_image_source(a, HUB_ITEM_ICON);
    uds_item_action_data_set_mime_type(a, HUB_MIME_TYPE);
    uds_item_action_data_set_placement(a, UDS_PLACEMENT_DEFAULT);
    uds_item_action_data_set_context_mask(a, CONTEXT_STATE);
    rc = uds_register_item_context_action(ctx(m_handle), ACCOUNT_ID, a);
    uds_item_action_data_destroy(a);
    qDebug() << "[Hub] open action rc=" << rc;

    m_ready = true;
    return true;
}

void HubNowPlaying::update(const QString &title, const QString &artist, bool playing, bool newTrack)
{
    if (title.isEmpty()) return;
    if (!init()) return;
    if (newTrack || m_timestamp == 0) m_timestamp = QDateTime::currentMSecsSinceEpoch();

    const QByteArray name = (QString::fromUtf8(playing ? "Đang phát: " : "Tạm dừng: ") + title).toUtf8();
    const QByteArray desc = artist.toUtf8();
    QByteArray id(ITEM_ID);

    uds_inbox_item_data_t *item = uds_inbox_item_data_create();
    uds_inbox_item_data_set_account_id(item, ACCOUNT_ID);
    uds_inbox_item_data_set_source_id(item, id.data());
    uds_inbox_item_data_set_name(item, name.constData());
    uds_inbox_item_data_set_description(item, desc.constData());
    uds_inbox_item_data_set_icon(item, HUB_ITEM_ICON);
    uds_inbox_item_data_set_mime_type(item, HUB_MIME_TYPE);
    uds_inbox_item_data_set_category_id(item, CATEGORY_ID);
    uds_inbox_item_data_set_timestamp(item, m_timestamp);
    // Lock screen: BB10 lists Hub accounts that have UNREAD items there (BBWeather, which the
    // owner sees on the Q20 lock screen, posts its Hub item the same way and declares
    // post_notification). Setting "lockscreen" (default on) -> unread 1; the notification flag
    // is raised only when the track changes, so play/pause does not alert again.
    const bool lock = QSettings().value("ui/lockscreen", true).toBool();
    uds_inbox_item_data_set_unread_count(item, lock ? 1 : 0);
    uds_inbox_item_data_set_total_count(item, 1);
    uds_inbox_item_data_set_context_state(item, CONTEXT_STATE);
    // never alert (no sound / LED / banner): the unread item alone puts ONYX on the lock screen
    uds_inbox_item_data_set_notification_state(item, false);

    int rc = m_hasItem ? uds_item_updated(ctx(m_handle), item) : UDS_ERROR_FAILED;
    if (rc != UDS_SUCCESS) rc = uds_item_added(ctx(m_handle), item);
    uds_inbox_item_data_destroy(item);
    m_hasItem = (rc == UDS_SUCCESS);
    if (rc != UDS_SUCCESS) qWarning() << "[Hub] item update failed rc=" << rc;
    else qDebug() << "[Hub] item ok unread=" << (lock ? 1 : 0) << "notify=0";
}

void HubNowPlaying::clear()
{
    if (!m_ready || !m_hasItem) return;
    QByteArray id(ITEM_ID);
    int rc = uds_item_removed(ctx(m_handle), ACCOUNT_ID, id.data());
    qDebug() << "[Hub] item removed rc=" << rc;
    m_hasItem = false;
}
