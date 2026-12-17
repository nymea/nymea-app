// SPDX-License-Identifier: GPL-3.0-or-later
#ifndef TIMEKEY_TEST_JSONRPCCLIENT_H
#define TIMEKEY_TEST_JSONRPCCLIENT_H

#include <QObject>
#include <QVariantMap>

class JsonRpcClient : public QObject
{
    Q_OBJECT
public:
    struct Request {
        int id;
        QString method;
        QVariantMap params;
    };

    bool connected() const { return m_connected; }
    bool authenticated() const { return m_authenticated; }
    QVariantMap experiences() const { return {{"Timekey", "1.0"}}; }
    void setConnected(bool connected) { m_connected = connected; emit connectedChanged(connected); }
    void setAuthenticated(bool authenticated) { m_authenticated = authenticated; emit authenticatedChanged(); }
    void registerNotificationHandler(QObject *, const QString &, const QString &) {}
    void unregisterNotificationHandler(QObject *) {}
    int sendCommand(const QString &method, const QVariantMap &params = {})
    {
        requests.append({++nextId, method, params});
        return nextId;
    }
    void reply(const Request &request, const QVariantMap &response)
    {
        emit responseReceived(request.id, response);
    }
    QList<Request> requests;
signals:
    void connectedChanged(bool connected);
    void authenticatedChanged();
    void currentHostChanged();
    void responseReceived(const int &commandId, const QVariantMap &response);
    void commandFailed(int commandId, const QString &error);
private:
    bool m_connected = false;
    bool m_authenticated = false;
    int nextId = 0;
};

#endif
