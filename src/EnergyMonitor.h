#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QTimer>
#include <QVariantList>

class EnergyMonitor : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString range           READ range          WRITE setRange  NOTIFY rangeChanged)
    Q_PROPERTY(QVariantList history    READ history        NOTIFY historyChanged)
    Q_PROPERTY(double currentDraw      READ currentDraw    NOTIFY currentDrawChanged)
    Q_PROPERTY(double solarProduction  READ solarProduction NOTIFY currentDrawChanged)
    Q_PROPERTY(double batteryPct       READ batteryPct      CONSTANT)
    Q_PROPERTY(QVariantList consumers  READ consumers       CONSTANT)

public:
    explicit EnergyMonitor(QObject *parent = nullptr);

    QString range() const { return m_range; }
    QVariantList history() const;
    double currentDraw() const { return m_currentDraw; }
    double solarProduction() const { return m_solar; }
    double batteryPct() const { return 84.0; }
    QVariantList consumers() const;

    void setRange(const QString &r);

signals:
    void rangeChanged();
    void historyChanged();
    void currentDrawChanged();

private slots:
    void tick();

private:
    QString m_range = "day";
    double m_currentDraw = 2.4;
    double m_solar = 4.1;
    QTimer m_timer;
};
