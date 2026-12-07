// SPDX-License-Identifier: GPL-3.0-or-later
#include "timekeymanager.h"

#include "jsonrpc/jsonrpcclient.h"

TimekeyManager::TimekeyManager(QObject *parent) : QObject(parent) {}

TimekeyManager::~TimekeyManager()
{
    if (m_engine) {
        m_engine->jsonRpcClient()->unregisterNotificationHandler(this);
        disconnect(m_engine->jsonRpcClient(), nullptr, this, nullptr);
    }
}

Engine *TimekeyManager::engine() const { return m_engine; }
QVariantMap TimekeyManager::status() const { return m_status; }
bool TimekeyManager::loading() const { return m_loading; }
bool TimekeyManager::busy() const { return m_busy; }

void TimekeyManager::setEngine(Engine *engine)
{
    if (m_engine == engine)
        return;
    if (m_engine) {
        m_engine->jsonRpcClient()->unregisterNotificationHandler(this);
        disconnect(m_engine->jsonRpcClient(), nullptr, this, nullptr);
    }
    m_engine = engine;
    setStatus({});
    emit engineChanged();
    if (!m_engine)
        return;
    connect(engine, &Engine::destroyed, this, [this, engine] { if (m_engine == engine) m_engine = nullptr; });
    auto *client = m_engine->jsonRpcClient();
    client->registerNotificationHandler(this, "Timekey", "notificationReceived");
    connect(client, &JsonRpcClient::authenticatedChanged, this, [this] {
        if (m_engine->jsonRpcClient()->authenticated())
            refresh();
        else
            setStatus({});
    });
    connect(client, &JsonRpcClient::connectedChanged, this, [this](bool connected) {
        if (!connected) {
            setStatus({});
            m_loading = false;
            m_busy = false;
            emit loadingChanged();
            emit busyChanged();
        }
    });
    refresh();
}

void TimekeyManager::refresh()
{
    if (!m_engine || !m_engine->jsonRpcClient()->authenticated()
            || !m_engine->jsonRpcClient()->experiences().contains("Timekey"))
        return;
    m_loading = true;
    emit loadingChanged();
    m_engine->jsonRpcClient()->sendCommand("Timekey.GetStatus", QVariantMap(), this, "getStatusResponse");
}

void TimekeyManager::startSupportRequest(const QString &description, const QString &contact)
{
    if (!m_engine || m_busy)
        return;
    m_busy = true;
    emit busyChanged();
    m_engine->jsonRpcClient()->sendCommand("Timekey.StartSupportRequest", {{"description", description}, {"contact", contact}}, this, "operationResponse");
}

void TimekeyManager::closeSupportRequest()
{
    if (!m_engine || m_busy)
        return;
    m_busy = true;
    emit busyChanged();
    m_engine->jsonRpcClient()->sendCommand("Timekey.SetRemoteAccess", {{"enabled", false}}, this, "operationResponse");
}

void TimekeyManager::setStatus(const QVariantMap &status)
{
    if (m_status == status)
        return;
    m_status = status;
    emit statusChanged();
}

void TimekeyManager::notificationReceived(const QVariantMap &data)
{
    const QString name = data.value("notification").toString();
    const QVariantMap params = data.value("params").toMap();
    if (name == "Timekey.StatusChanged")
        setStatus(params.value("status").toMap());
    else if (name == "Timekey.RequestChanged" || name == "Timekey.SwitchChanged")
        refresh();
    else if (name == "Timekey.ErrorOccurred" && !m_busy)
        emit operationFailed(params.value("message").toString());
}

void TimekeyManager::getStatusResponse(int, const QVariantMap &response)
{
    setStatus(response.value("status").toMap());
    m_loading = false;
    emit loadingChanged();
}

void TimekeyManager::operationResponse(int, const QVariantMap &response)
{
    m_busy = false;
    emit busyChanged();
    if (response.value("timekeyError").toString() != "NoError") {
        const QString message = response.value("message").toString();
        emit operationFailed(message.isEmpty() ? tr("The support request could not be updated.") : message);
    }
    refresh();
}
