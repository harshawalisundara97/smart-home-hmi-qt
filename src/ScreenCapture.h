#pragma once
#include <QString>

class QQuickWindow;

// Developer tool: drives the UI through a list of states and saves a PNG of
// each one. Enabled only with `--capture-plan <plan.json> --capture-dir <dir>`.
//
// plan.json is an array of shots:
//   [{ "file": "dashboard.png", "screen": "dashboard",
//      "width": 1280, "height": 800, "dark": true, "overlay": "" }]
//
// The root QML object may implement `applyCaptureState(screen, dark, overlay)`;
// otherwise `navigateTo(screen)` is called.
bool startScreenCapture(QQuickWindow *window, const QString &planPath, const QString &outDir);
