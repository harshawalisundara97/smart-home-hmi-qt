#pragma once
#include <QObject>
#include <QQmlEngine>
#include <QVariantList>

class SceneManager : public QObject
{
    Q_OBJECT
    QML_ELEMENT
    QML_SINGLETON
    Q_PROPERTY(QString currentScene  READ currentScene WRITE setCurrentScene NOTIFY currentSceneChanged)
    Q_PROPERTY(QVariantList scenes   READ scenes       CONSTANT)
    Q_PROPERTY(QVariantList automations READ automations NOTIFY automationsChanged)

public:
    explicit SceneManager(QObject *parent = nullptr);
    QString currentScene() const { return m_current; }
    void setCurrentScene(const QString &s);

    QVariantList scenes() const;
    QVariantList automations() const { return m_automations; }

    Q_INVOKABLE void setAutomationEnabled(int index, bool enabled);

signals:
    void currentSceneChanged();
    void automationsChanged();

private:
    QString m_current = QStringLiteral("Movie Night");
    QVariantList m_automations;
    void seedAutomations();
};
