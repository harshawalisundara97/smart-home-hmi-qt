#include "LightingController.h"

LightingController::LightingController(QObject *parent) : QObject(parent)
{
    seed();
}

void LightingController::seed()
{
    auto room = [](bool on, int b, int ct) {
        QVariantMap r;
        r["on"] = on;
        r["brightness"] = b;
        r["colorTemp"] = ct;
        return r;
    };
    m_rooms["lr"]  = room(true,  65, 30);
    m_rooms["kt"]  = room(true,  80, 70);
    m_rooms["dn"]  = room(false, 0,  40);
    m_rooms["br1"] = room(false, 30, 20);
    m_rooms["br2"] = room(false, 0,  30);
    m_rooms["bt"]  = room(true,  90, 65);
    m_rooms["gr"]  = room(false, 0,  50);
    m_rooms["ha"]  = room(true,  40, 35);
    emit roomsChanged();
}

int LightingController::activeCount() const
{
    int n = 0;
    for (auto it = m_rooms.constBegin(); it != m_rooms.constEnd(); ++it)
        if (it.value().toMap().value("on").toBool()) ++n;
    return n;
}

void LightingController::setOn(const QString &id, bool on)
{
    if (!m_rooms.contains(id)) return;
    QVariantMap r = m_rooms[id].toMap();
    r["on"] = on;
    if (!on) r["brightness"] = 0;
    else if (r["brightness"].toInt() == 0) r["brightness"] = 60;
    m_rooms[id] = r;
    emit roomsChanged();
}

void LightingController::setBrightness(const QString &id, int b)
{
    if (!m_rooms.contains(id)) return;
    QVariantMap r = m_rooms[id].toMap();
    r["brightness"] = qBound(0, b, 100);
    r["on"] = b > 0;
    m_rooms[id] = r;
    emit roomsChanged();
}

void LightingController::setColorTemp(const QString &id, int ct)
{
    if (!m_rooms.contains(id)) return;
    QVariantMap r = m_rooms[id].toMap();
    r["colorTemp"] = qBound(0, ct, 100);
    m_rooms[id] = r;
    emit roomsChanged();
}

void LightingController::allOn()
{
    for (auto it = m_rooms.begin(); it != m_rooms.end(); ++it) {
        QVariantMap r = it.value().toMap();
        r["on"] = true;
        if (r["brightness"].toInt() == 0) r["brightness"] = 70;
        it.value() = r;
    }
    emit roomsChanged();
}

void LightingController::allOff()
{
    for (auto it = m_rooms.begin(); it != m_rooms.end(); ++it) {
        QVariantMap r = it.value().toMap();
        r["on"] = false;
        r["brightness"] = 0;
        it.value() = r;
    }
    emit roomsChanged();
}

void LightingController::applyScene(const QString &name)
{
    if (name == "Bright") {
        for (auto it = m_rooms.begin(); it != m_rooms.end(); ++it) {
            QVariantMap r = it.value().toMap();
            r["on"] = true; r["brightness"] = 100; r["colorTemp"] = 80;
            it.value() = r;
        }
    } else if (name == "Relax") {
        for (auto it = m_rooms.begin(); it != m_rooms.end(); ++it) {
            QVariantMap r = it.value().toMap();
            r["on"] = true; r["brightness"] = 35; r["colorTemp"] = 15;
            it.value() = r;
        }
    } else if (name == "Cinema") {
        allOff();
        QVariantMap r = m_rooms["lr"].toMap();
        r["on"] = true; r["brightness"] = 12; r["colorTemp"] = 25;
        m_rooms["lr"] = r;
    } else if (name == "Reading") {
        allOff();
        QVariantMap r = m_rooms["lr"].toMap();
        r["on"] = true; r["brightness"] = 85; r["colorTemp"] = 60;
        m_rooms["lr"] = r;
    }
    emit roomsChanged();
}
