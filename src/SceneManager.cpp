#include "SceneManager.h"

SceneManager::SceneManager(QObject *parent) : QObject(parent) {}

void SceneManager::setCurrentScene(const QString &s)
{
    if (m_current == s) return;
    m_current = s;
    emit currentSceneChanged();
}

QVariantList SceneManager::scenes() const
{
    QVariantList l;
    auto add = [&](const QString &n, const QString &i, const QString &c) {
        QVariantMap m;
        m["name"] = n; m["icon"] = i; m["color"] = c;
        l.append(m);
    };
    add("Movie Night", "film", "#22d3c5");
    add("Morning",     "sun",  "#f5b441");
    add("Away",        "lock", "#b8c8db");
    add("Night",       "moon", "#22d3c5");
    add("Dinner",      "bulb", "#f5b441");
    add("Wake Up",     "sun",  "#f5b441");
    return l;
}

QVariantList SceneManager::automations() const
{
    QVariantList l;
    auto add = [&](const QString &t, const QString &then, bool en) {
        QVariantMap m;
        m["trig"] = t; m["then"] = then; m["enabled"] = en;
        l.append(m);
    };
    add("Sunset",            "Run \"Evening\" scene",                  true);
    add("Front Door opens",  "Disarm + Lights on (entry)",             true);
    add("Motion · Backyard", "Notify + Record 30s clip",               true);
    add("No motion 20 min",  "Lights off in unoccupied rooms",         true);
    add("Temp > 78°F",       "HVAC cool to 72°",                       true);
    add("Weekday 06:30",     "Run \"Wake Up\" scene",                  false);
    add("All users away",    "Run \"Away\" + arm system",              true);
    add("Storm forecast",    "Charge battery + close blinds",          false);
    return l;
}
