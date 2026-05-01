#include "ClimateController.h"
#include <QtMath>
#include <QRandomGenerator>

ClimateController::ClimateController(QObject *parent) : QObject(parent)
{
    connect(&m_pollTimer, &QTimer::timeout, this, &ClimateController::simulateTick);
    m_pollTimer.start(3000); // simulate sensor poll every 3s
}

void ClimateController::setTargetTemp(double t)
{
    t = qBound(50.0, t, 90.0);
    if (qFuzzyCompare(m_targetTemp, t)) return;
    m_targetTemp = t;
    emit targetTempChanged();
}

void ClimateController::setMode(const QString &m)
{
    if (m_mode == m) return;
    m_mode = m;
    emit modeChanged();
}

void ClimateController::setFanMode(const QString &m)
{
    if (m_fanMode == m) return;
    m_fanMode = m;
    emit fanModeChanged();
}

void ClimateController::simulateTick()
{
    // Drift current temp toward target, with mild noise
    const double delta = (m_targetTemp - m_currentTemp) * 0.08;
    const double noise = (QRandomGenerator::global()->bounded(20) - 10) / 100.0;
    m_currentTemp = qBound(50.0, m_currentTemp + delta + noise, 90.0);
    emit currentTempChanged();

    m_humidity += (QRandomGenerator::global()->bounded(40) - 20) / 100.0;
    m_humidity = qBound(30.0, m_humidity, 65.0);
    emit humidityChanged();
}
