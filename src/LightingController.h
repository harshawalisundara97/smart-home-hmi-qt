#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QVariantMap>

class LightingController : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QVariantMap rooms READ rooms NOTIFY roomsChanged)
    Q_PROPERTY(int activeCount   READ activeCount NOTIFY roomsChanged)

public:
    explicit LightingController(QObject *parent = nullptr);

    QVariantMap rooms() const { return m_rooms; }
    int activeCount() const;

    Q_INVOKABLE void setOn(const QString &id, bool on);
    Q_INVOKABLE void setBrightness(const QString &id, int b);
    Q_INVOKABLE void setColorTemp(const QString &id, int ct);
    Q_INVOKABLE void allOn();
    Q_INVOKABLE void allOff();
    Q_INVOKABLE void applyScene(const QString &name);

signals:
    void roomsChanged();

private:
    QVariantMap m_rooms;
    void seed();
};
