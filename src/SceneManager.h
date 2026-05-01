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
    Q_PROPERTY(QVariantList automations READ automations CONSTANT)

public:
    explicit SceneManager(QObject *parent = nullptr);
    QString currentScene() const { return m_current; }
    void setCurrentScene(const QString &s);

    QVariantList scenes() const;
    QVariantList automations() const;

signals:
    void currentSceneChanged();

private:
    QString m_current = QStringLiteral("Movie");
};
