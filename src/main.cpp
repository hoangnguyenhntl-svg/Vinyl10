#include <bb/cascades/Application>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/AbstractPane>
#include <QCoreApplication>
#include <QTimer>
#include <QTextCodec>
#include <QtDeclarative/QDeclarativeEngine>
#include <QtDeclarative/QDeclarativeContext>
#include <QFile>
#include <QDateTime>
#include <stdio.h>

#include "Library.hpp"
#include "Player.hpp"
#include "Playlists.hpp"
#include "Lyrics.hpp"

using namespace bb::cascades;

// Log file the user can send back: /accounts/1000/shared/misc/vinyl_log.txt (File Manager > Misc).
static FILE *g_log = 0;
static void logHandler(QtMsgType type, const char *msg)
{
    const char *lvl = type == QtDebugMsg ? "D" : type == QtWarningMsg ? "W" : "E";
    fprintf(stderr, "%s\n", msg);
    if (g_log) {
        fprintf(g_log, "%s %s %s\n", QDateTime::currentDateTime().toString("MM-dd hh:mm:ss.zzz").toLatin1().constData(), lvl, msg);
        fflush(g_log);
    }
}
static void openLog()
{
    const char *path = "/accounts/1000/shared/misc/vinyl_log.txt";
    QFile f(path);
    bool big = f.exists() && f.size() > 512 * 1024;
    g_log = fopen(path, big ? "w" : "a");
    qInstallMsgHandler(logHandler);
    qDebug("==== Vinyl start %s ====", QDateTime::currentDateTime().toString(Qt::ISODate).toLatin1().constData());
}

Q_DECL_EXPORT int main(int argc, char **argv)
{
    QTextCodec::setCodecForCStrings(QTextCodec::codecForName("UTF-8"));
    Application app(argc, argv);
    openLog();
    QCoreApplication::setOrganizationName("Vinyl");
    QCoreApplication::setApplicationName("Vinyl");

    Library *library = new Library(&app);
    Player *player = new Player(&app);
    Playlists *playlists = new Playlists(&app);
    Lyrics *lyrics = new Lyrics(&app);

    QmlDocument *qml = QmlDocument::create("asset:///main.qml").parent(&app);
    // Root-context properties are visible to every document, including ListItemComponents
    // and pages created from ComponentDefinition.
    QDeclarativeContext *root = qml->defaultDeclarativeEngine()->rootContext();
    root->setContextProperty("library", library);
    root->setContextProperty("player", player);
    root->setContextProperty("playlists", playlists);
    root->setContextProperty("lyrics", lyrics);

    AbstractPane *pane = qml->createRootObject<AbstractPane>();
    app.setScene(pane);

    // scan after the first frame so the UI shows instantly from cache
    QTimer::singleShot(400, library, SLOT(rescan()));

    return Application::exec();
}
