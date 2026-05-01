#include "EnergyMonitor.h"
#include <QRandomGenerator>

EnergyMonitor::EnergyMonitor(QObject *parent) : QObject(parent)
{
    connect(&m_timer, &QTimer::timeout, this, &EnergyMonitor::tick);
    m_timer.start(2000);
}

void EnergyMonitor::setRange(const QString &r)
{
    if (m_range == r) return;
    m_range = r;
    emit rangeChanged();
    emit historyChanged();
}

void EnergyMonitor::tick()
{
    m_currentDraw += (QRandomGenerator::global()->bounded(20) - 10) / 100.0;
    m_currentDraw = qBound(0.5, m_currentDraw, 5.0);
    m_solar += (QRandomGenerator::global()->bounded(20) - 10) / 100.0;
    m_solar = qBound(0.0, m_solar, 6.0);
    emit currentDrawChanged();
}

QVariantList EnergyMonitor::history() const
{
    QVariantList out;
    if (m_range == "day") {
        const double pts[] = {0.8,0.6,0.5,0.5,0.6,1.1,2.2,3.1,2.8,2.1,1.9,2.0,
                              2.4,2.2,2.0,2.1,2.5,3.4,3.8,3.1,2.4,1.8,1.4,1.0};
        for (double v : pts) out.append(v);
    } else if (m_range == "week") {
        const double pts[] = {42,48,45,50,52,38,35};
        for (double v : pts) out.append(v);
    } else {
        const double pts[] = {40,42,38,45,48,50,52,49,46,44,42,40,38,42,45,
                              48,50,52,48,45,42,40,38,42,46,48,50,46,44,42};
        for (double v : pts) out.append(v);
    }
    return out;
}

QVariantList EnergyMonitor::consumers() const
{
    QVariantList l;
    auto add = [&](const QString &n, double v, int p, const QString &s) {
        QVariantMap m;
        m["name"] = n; m["value"] = v; m["pct"] = p; m["sub"] = s;
        l.append(m);
    };
    add("HVAC Compressor", 1.42, 100, "Cooling · main");
    add("EV Charger",      0.00, 0,   "Standby · idle");
    add("Water Heater",    0.62, 44,  "Cycling");
    add("Kitchen Lights",  0.18, 13,  "4 fixtures · 78%");
    add("Living Rm Lights",0.12, 8,   "6 fixtures · 65%");
    add("Network · Server",0.06, 4,   "Always-on");
    return l;
}
