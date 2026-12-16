#include "SceneManager.h"

SceneManager::SceneManager(QObject *parent) : QObject(parent)
{
    seedAutomations();
}

void SceneManager::setCurrentScene(const QString &s)
{
    if (m_current == s) return;
    m_current = s;
    emit currentSceneChanged();
}

QVariantList SceneManager::scenes() const
{
    // `preset` names a LightingController::applyScene() preset ("" = lights
    // unchanged). `description` states exactly what that preset does.
    QVariantList l;
    auto add = [&](const QString &n, const QString &i, const QString &c,
                   const QString &preset, const QString &desc) {
        QVariantMap m;
        m["name"] = n; m["icon"] = i; m["color"] = c;
        m["preset"] = preset; m["description"] = desc;
        l.append(m);
    };
    add("Movie Night", "film", "#22d3c5", "Cinema",  "Living room dimmed to 12%, all other lights off");
    add("Morning",     "sun",  "#f5b441", "Bright",  "All lights on at 100%, cool white");
    add("Away",        "lock", "#b8c8db", "",        "Sets the active scene only; lights unchanged");
    add("Night",       "moon", "#22d3c5", "Relax",   "All lights at 35%, warm white");
    add("Dinner",      "bulb", "#f5b441", "Relax",   "All lights at 35%, warm white");
    add("Wake Up",     "sun",  "#f5b441", "Bright",  "All lights on at 100%, cool white");
    return l;
}

void SceneManager::seedAutomations()
{
    auto add = [&](const QString &t, const QString &then, bool en) {
        QVariantMap m;
        m["trig"] = t; m["then"] = then; m["enabled"] = en;
        m_automations.append(m);
    };
    add("Sunset",            "Run \"Evening\" scene",                  true);
    add("Front Door opens",  "Disarm + Lights on (entry)",             true);
    add("Motion · Backyard", "Notify + Record 30s clip",               true);
    add("No motion 20 min",  "Lights off in unoccupied rooms",         true);
    add("Temp > 78°F",       "HVAC cool to 72°",                       true);
    add("Weekday 06:30",     "Run \"Wake Up\" scene",                  false);
    add("All users away",    "Run \"Away\" + arm system",              true);
    add("Storm forecast",    "Charge battery + close blinds",          false);
}

void SceneManager::setAutomationEnabled(int index, bool enabled)
{
    if (index < 0 || index >= m_automations.size()) return;
    QVariantMap m = m_automations[index].toMap();
    if (m.value("enabled").toBool() == enabled) return;
    m["enabled"] = enabled;
    m_automations[index] = m;
    emit automationsChanged();
}
