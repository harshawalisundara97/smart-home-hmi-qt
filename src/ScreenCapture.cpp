#include "ScreenCapture.h"

#include <QCoreApplication>
#include <QDir>
#include <QFile>
#include <QImage>
#include <QJsonArray>
#include <QJsonDocument>
#include <QJsonObject>
#include <QQuickItem>
#include <QQuickWindow>
#include <QTimer>
#include <QVariant>
#include <memory>

namespace {
struct Shot {
    QString file;
    QString screen;
    QString overlay;
    int width = 1280;
    int height = 800;
    bool dark = true;
};

struct CaptureRun {
    QQuickWindow *window = nullptr;
    QString outDir;
    QList<Shot> shots;
    int index = 0;
};

// Reports visible text that is elided/truncated and items that spill past the
// right edge of the window without a clipping ancestor. Written to stderr.
bool clippedByAncestor(QQuickItem *item)
{
    for (QQuickItem *p = item->parentItem(); p; p = p->parentItem())
        if (p->clip()) return true;
    return false;
}

bool effectivelyVisible(QQuickItem *item)
{
    for (QQuickItem *p = item; p; p = p->parentItem())
        if (!p->isVisible() || p->opacity() <= 0.01) return false;
    return true;
}

struct TextBox { QRectF rect; QString text; QQuickItem *clipRoot; };

QQuickItem *nearestClip(QQuickItem *item)
{
    for (QQuickItem *p = item->parentItem(); p; p = p->parentItem())
        if (p->clip()) return p;
    return nullptr;
}

void auditItem(QQuickItem *item, int winW, int winH, const QString &shot, QList<TextBox> *texts)
{
    if (!effectivelyVisible(item)) return;
    const QString cls = QString::fromLatin1(item->metaObject()->className());
    const QRectF r = item->mapRectToScene(QRectF(0, 0, item->width(), item->height()));
    if (cls.startsWith("QQuickText") && !item->property("text").toString().isEmpty()) {
        // Use the painted text bounds, not the item box.
        const QRectF pr(0, 0, item->property("contentWidth").toReal(), item->property("contentHeight").toReal());
        QQuickItem *clipRoot = nearestClip(item);
        QRectF sr = item->mapRectToScene(pr);
        if (clipRoot) sr = sr.intersected(clipRoot->mapRectToScene(QRectF(0, 0, clipRoot->width(), clipRoot->height())));
        if (!sr.isEmpty() && sr.top() >= 0 && sr.bottom() <= winH)
            texts->append({ sr, item->property("text").toString(), clipRoot });
    }
    if (cls.startsWith("QQuickText") && item->property("truncated").toBool()) {
        qWarning("audit[%s]: truncated text \"%s\" (w=%.0f)", qPrintable(shot),
                 qPrintable(item->property("text").toString().left(60)), item->width());
    }
    if (r.width() > 0 && r.right() > winW + 1 && !clippedByAncestor(item)) {
        qWarning("audit[%s]: %s overflows right edge (%.0f > %d) text=\"%s\"", qPrintable(shot),
                 qPrintable(cls), r.right(), winW, qPrintable(item->property("text").toString().left(40)));
    }
    Q_UNUSED(winH)
    const auto kids = item->childItems();
    for (QQuickItem *c : kids) auditItem(c, winW, winH, shot, texts);
}

void auditWindow(QQuickWindow *w, const QString &shot)
{
    QList<TextBox> texts;
    auditItem(w->contentItem(), w->width(), w->height(), shot, &texts);
    if (qEnvironmentVariableIsSet("CAPTURE_AUDIT_VERBOSE")) qInfo("audit[%s]: %lld text items", qPrintable(shot), (long long)texts.size());
    for (int i = 0; i < texts.size(); ++i)
        for (int j = i + 1; j < texts.size(); ++j) {
            const QRectF x = texts[i].rect.adjusted(1, 1, -1, -1).intersected(texts[j].rect.adjusted(1, 1, -1, -1));
            if (x.width() > 2 && x.height() > 2)
                qWarning("audit[%s]: overlapping text \"%s\" / \"%s\"", qPrintable(shot),
                         qPrintable(texts[i].text.left(30)), qPrintable(texts[j].text.left(30)));
        }
}

void runStep(const std::shared_ptr<CaptureRun> &run)
{
    if (run->index >= run->shots.size()) {
        QCoreApplication::quit();
        return;
    }
    const Shot shot = run->shots.at(run->index);
    QQuickWindow *w = run->window;
    w->resize(shot.width, shot.height);

    // Let the resize settle before switching state, then wait for transitions.
    QTimer::singleShot(250, w, [run, shot, w] {
        const int idx = w->metaObject()->indexOfMethod("applyCaptureState(QVariant,QVariant,QVariant)");
        if (idx >= 0) {
            QMetaObject::invokeMethod(w, "applyCaptureState",
                                      Q_ARG(QVariant, shot.screen),
                                      Q_ARG(QVariant, shot.dark),
                                      Q_ARG(QVariant, shot.overlay));
        } else {
            QMetaObject::invokeMethod(w, "navigateTo", Q_ARG(QVariant, shot.screen));
        }
        QTimer::singleShot(1400, w, [run, shot, w] {
            auditWindow(w, shot.file);
            const QImage img = w->grabWindow();
            const QString path = QDir(run->outDir).filePath(shot.file);
            if (!img.save(path))
                qWarning("capture: failed to save %s", qPrintable(path));
            else
                qInfo("capture: %s (%dx%d)", qPrintable(path), img.width(), img.height());
            ++run->index;
            runStep(run);
        });
    });
}
} // namespace

bool startScreenCapture(QQuickWindow *window, const QString &planPath, const QString &outDir)
{
    QFile f(planPath);
    if (!window || !f.open(QIODevice::ReadOnly)) {
        qWarning("capture: cannot open plan %s", qPrintable(planPath));
        return false;
    }
    const QJsonArray arr = QJsonDocument::fromJson(f.readAll()).array();
    auto run = std::make_shared<CaptureRun>();
    run->window = window;
    run->outDir = outDir;
    QDir().mkpath(outDir);
    for (const QJsonValue &v : arr) {
        const QJsonObject o = v.toObject();
        Shot s;
        s.file = o.value("file").toString();
        s.screen = o.value("screen").toString("dashboard");
        s.overlay = o.value("overlay").toString();
        s.width = o.value("width").toInt(1280);
        s.height = o.value("height").toInt(800);
        s.dark = o.value("dark").toBool(true);
        if (!s.file.isEmpty())
            run->shots.append(s);
    }
    QTimer::singleShot(1200, window, [run] { runStep(run); });
    return true;
}
