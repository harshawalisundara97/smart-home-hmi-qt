#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QFontDatabase>
#include <QDir>

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName("SmartHomeHMI");
    QGuiApplication::setOrganizationName("HMI");

    QQuickStyle::setStyle("Basic");

    // Load embedded fonts (drop TTFs into assets/fonts/ — see README)
    const QStringList fontFiles = {
        ":/qt/qml/SmartHomeHMI/assets/fonts/Rajdhani-Regular.ttf",
        ":/qt/qml/SmartHomeHMI/assets/fonts/Rajdhani-SemiBold.ttf",
        ":/qt/qml/SmartHomeHMI/assets/fonts/Rajdhani-Bold.ttf",
        ":/qt/qml/SmartHomeHMI/assets/fonts/SourceSans3-Regular.ttf",
        ":/qt/qml/SmartHomeHMI/assets/fonts/SourceSans3-SemiBold.ttf",
        ":/qt/qml/SmartHomeHMI/assets/fonts/JetBrainsMono-Regular.ttf"
    };
    for (const QString &f : fontFiles) {
        QFontDatabase::addApplicationFont(f);
    }

    QQmlApplicationEngine engine;
    engine.load(QUrl(QStringLiteral("qrc:/qt/qml/SmartHomeHMI/Main.qml")));

    if (engine.rootObjects().isEmpty())
        return -1;

    return app.exec();
}
