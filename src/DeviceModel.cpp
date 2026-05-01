#include "DeviceModel.h"

DeviceModel::DeviceModel(QObject *parent) : QAbstractListModel(parent)
{
    m_data = {
        {"Living Rm Lights", "LR-01", "ok",   "78%"},
        {"HVAC Compressor",  "CL-MN", "ok",   "COOL"},
        {"Front Door Lock",  "SC-01", "ok",   "LOCK"},
        {"Garage Sensor",    "SC-04", "warn", "OPEN"},
        {"Solar Inverter",   "EN-01", "ok",   "4.1kW"},
    };
}

QVariant DeviceModel::data(const QModelIndex &i, int role) const
{
    if (!i.isValid() || i.row() >= m_data.size()) return {};
    const Device &d = m_data[i.row()];
    switch (role) {
        case NameRole:  return d.name;
        case ZoneRole:  return d.zone;
        case ToneRole:  return d.tone;
        case ValueRole: return d.value;
    }
    return {};
}

QHash<int, QByteArray> DeviceModel::roleNames() const
{
    return { {NameRole, "name"}, {ZoneRole, "zone"}, {ToneRole, "tone"}, {ValueRole, "value"} };
}
