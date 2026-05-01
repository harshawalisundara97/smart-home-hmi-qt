#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QTimer>

class ClimateController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(double currentTemp READ currentTemp NOTIFY currentTempChanged)
    Q_PROPERTY(double targetTemp  READ targetTemp  WRITE setTargetTemp NOTIFY targetTempChanged)
    Q_PROPERTY(QString mode       READ mode        WRITE setMode       NOTIFY modeChanged)
    Q_PROPERTY(double humidity    READ humidity    NOTIFY humidityChanged)
    Q_PROPERTY(QString fanMode    READ fanMode     WRITE setFanMode    NOTIFY fanModeChanged)

public:
    explicit ClimateController(QObject *parent = nullptr);

    double currentTemp() const { return m_currentTemp; }
    double targetTemp()  const { return m_targetTemp; }
    QString mode()       const { return m_mode; }
    double humidity()    const { return m_humidity; }
    QString fanMode()    const { return m_fanMode; }

    void setTargetTemp(double t);
    void setMode(const QString &m);
    void setFanMode(const QString &m);

signals:
    void currentTempChanged();
    void targetTempChanged();
    void modeChanged();
    void humidityChanged();
    void fanModeChanged();

private slots:
    void simulateTick();

private:
    double  m_currentTemp = 71.4;
    double  m_targetTemp  = 72.0;
    double  m_humidity    = 46.0;
    QString m_mode        = QStringLiteral("cool");
    QString m_fanMode     = QStringLiteral("auto");
    QTimer  m_pollTimer;
};
