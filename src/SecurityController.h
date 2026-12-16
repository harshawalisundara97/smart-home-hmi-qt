#pragma once
#include <QObject>
#include <QAbstractListModel>
#include <QQmlEngine>

struct Sensor {
    QString name;
    QString zone;
    QString type;   // "door" | "window"
    bool open;
};

class SensorModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ANONYMOUS
public:
    enum Roles { NameRole = Qt::UserRole + 1, ZoneRole, TypeRole, OpenRole };
    explicit SensorModel(QObject *p = nullptr);
    int rowCount(const QModelIndex& = {}) const override { return m_data.size(); }
    QVariant data(const QModelIndex &i, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
private:
    QVector<Sensor> m_data;
};

class SecurityController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(bool armed              READ armed         NOTIFY armedChanged)
    Q_PROPERTY(QString armMode         READ armMode       NOTIFY armedChanged)
    Q_PROPERTY(SensorModel* sensors    READ sensors       CONSTANT)
    Q_PROPERTY(QVariantList eventLog   READ eventLog      NOTIFY eventLogChanged)

public:
    explicit SecurityController(QObject *parent = nullptr);

    bool armed() const { return m_armed; }
    QString armMode() const { return m_armed ? QStringLiteral("STAY") : QStringLiteral("OFF"); }
    SensorModel *sensors() { return &m_sensors; }
    QVariantList eventLog() const { return m_log; }

    Q_INVOKABLE bool tryToggleArm(const QString &pin);

signals:
    void armedChanged();
    void eventLogChanged();
    void pinFailed();

private:
    bool m_armed = true;
    QString m_pin = QStringLiteral("1234");
    SensorModel m_sensors;
    QVariantList m_log;

    void seedLog();
    void pushEvent(const QString &t, const QString &e, const QString &tone, const QString &sub);
};
