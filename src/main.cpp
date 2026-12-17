#include <QGuiApplication>
#include <QQmlApplicationEngine>
#include <QQuickStyle>
#include <QFontDatabase>
#include <QDir>
#include <QQuickWindow>
#include <QIcon>
#include "ScreenCapture.h"

int main(int argc, char *argv[])
{
    QGuiApplication app(argc, argv);
    QGuiApplication::setApplicationName("SmartHomeHMI");
    QGuiApplication::setApplicationDisplayName("Compass Smart Home");
    QGuiApplication::setOrganizationName("HMI");
    QGuiApplication::setWindowIcon(QIcon(":/qt/qml/SmartHomeHMI/assets/brand/compass-mark-dark.jpg"));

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

    // Developer tool: --capture-plan <plan.json> --capture-dir <dir>
    const QStringList args = app.arguments();
    const int planIdx = args.indexOf("--capture-plan");
    const int dirIdx  = args.indexOf("--capture-dir");
    if (planIdx > 0 && dirIdx > 0 && planIdx + 1 < args.size() && dirIdx + 1 < args.size()) {
        auto *window = qobject_cast<QQuickWindow *>(engine.rootObjects().constFirst());
        if (!startScreenCapture(window, args.at(planIdx + 1), args.at(dirIdx + 1)))
            return -1;
    }

    return app.exec();
}
