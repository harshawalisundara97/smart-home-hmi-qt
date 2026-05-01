#include "SecurityController.h"
#include <QDateTime>

SensorModel::SensorModel(QObject *p) : QAbstractListModel(p)
{
    m_data = {
        {"Front Door",     "D-01", "door",   false},
        {"Back Door",      "D-02", "door",   false},
        {"Garage Side",    "D-03", "door",   false},
        {"LR Window N",    "W-01", "window", false},
        {"LR Window S",    "W-02", "window", false},
        {"Kitchen Window", "W-03", "window", true },
        {"BR1 Window",     "W-04", "window", false},
        {"BR2 Window",     "W-05", "window", false},
        {"Bath Window",    "W-06", "window", false},
        {"Garage Door",    "D-04", "door",   false},
    };
}

QVariant SensorModel::data(const QModelIndex &i, int role) const
{
    if (!i.isValid() || i.row() >= m_data.size()) return {};
    const Sensor &s = m_data[i.row()];
    switch (role) {
        case NameRole: return s.name;
        case ZoneRole: return s.zone;
        case TypeRole: return s.type;
        case OpenRole: return s.open;
    }
    return {};
}

QHash<int, QByteArray> SensorModel::roleNames() const
{
    return { {NameRole, "name"}, {ZoneRole, "zone"}, {TypeRole, "type"}, {OpenRole, "open"} };
}

SecurityController::SecurityController(QObject *parent) : QObject(parent), m_sensors(this)
{
    seedLog();
}

void SecurityController::seedLog()
{
    pushEvent("14:32", "Motion · Backyard",      "warn",   "Camera 02 · 4s clip");
    pushEvent("13:18", "Door open · Garage Side", "mute",   "Disarmed");
    pushEvent("12:04", "Motion · Front Door",     "mute",   "Package detected");
    pushEvent("09:45", "System armed · Stay",     "accent", "User: Admin");
    pushEvent("08:12", "Motion · Driveway",       "mute",   "Camera 04 · vehicle");
    pushEvent("07:30", "Door unlock · Front",     "accent", "Auto-disarm");
}

void SecurityController::pushEvent(const QString &t, const QString &e, const QString &tone, const QString &sub)
{
    QVariantMap row;
    row["time"] = t; row["event"] = e; row["tone"] = tone; row["sub"] = sub;
    m_log.append(row);
    emit eventLogChanged();
}

bool SecurityController::tryToggleArm(const QString &pin)
{
    if (pin != m_pin) {
        emit pinFailed();
        return false;
    }
    m_armed = !m_armed;
    pushEvent(QDateTime::currentDateTime().toString("HH:mm"),
              m_armed ? "System armed · Stay" : "System disarmed",
              "accent", "User: Admin");
    emit armedChanged();
    return true;
}
