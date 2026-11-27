#include <bb/cascades/Application>
#include <bb/cascades/QmlDocument>
#include <bb/cascades/AbstractPane>
#include <QCoreApplication>
#include <QTimer>
#include <QTextCodec>
#include <QtDeclarative/QDeclarativeEngine>
#include <QtDeclarative/QDeclarativeContext>

#include "Library.hpp"
#include "Player.hpp"

using namespace bb::cascades;

Q_DECL_EXPORT int main(int argc, char **argv)
{
    QTextCodec::setCodecForCStrings(QTextCodec::codecForName("UTF-8"));
    Application app(argc, argv);
    QCoreApplication::setOrganizationName("Vinyl");
    QCoreApplication::setApplicationName("Vinyl");

    Library *library = new Library(&app);
    Player *player = new Player(&app);

    QmlDocument *qml = QmlDocument::create("asset:///main.qml").parent(&app);
    // Root-context properties are visible to every document, including ListItemComponents
    // and pages created from ComponentDefinition.
    QDeclarativeContext *root = qml->defaultDeclarativeEngine()->rootContext();
    root->setContextProperty("library", library);
    root->setContextProperty("player", player);

    AbstractPane *pane = qml->createRootObject<AbstractPane>();
    app.setScene(pane);

    // scan after the first frame so the UI shows instantly from cache
    QTimer::singleShot(400, library, SLOT(rescan()));

    return Application::exec();
}
