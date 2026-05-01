#pragma once
#include <QAbstractListModel>
#include <QQmlEngine>

struct Device {
    QString name;
    QString zone;
    QString tone;
    QString value;
};

class DeviceModel : public QAbstractListModel
{
    Q_OBJECT
    QML_ELEMENT
public:
    enum Roles { NameRole = Qt::UserRole + 1, ZoneRole, ToneRole, ValueRole };
    explicit DeviceModel(QObject *parent = nullptr);
    int rowCount(const QModelIndex& = {}) const override { return m_data.size(); }
    QVariant data(const QModelIndex &i, int role) const override;
    QHash<int, QByteArray> roleNames() const override;
private:
    QVector<Device> m_data;
};
