// SPDX-License-Identifier: GPL-3.0-or-later
#include "timekeymanager.h"

#include "jsonrpc/jsonrpcclient.h"

TimekeyManager::TimekeyManager(QObject *parent) : TimekeyManager(45000, parent) {}

TimekeyManager::TimekeyManager(int prepareTimeoutMs, QObject *parent) : QObject(parent)
{
    m_prepareTimer.setSingleShot(true);
    m_prepareTimer.setInterval(prepareTimeoutMs);
    connect(&m_prepareTimer, &QTimer::timeout, this, [this] {
        finishPrepare({}, tr("Timekey did not respond in time."));
    });
}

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
    if (m_prepareCommandId != -1)
        finishPrepare({}, tr("The gateway connection changed."));
    if (m_operationCommandId != -1) {
        m_operationCommandId = -1;
        m_busy = false;
        emit busyChanged();
    }
    finishRefresh({});
    emit engineChanged();
    if (!m_engine)
        return;
    connect(engine, &Engine::destroyed, this, [this, engine] { if (m_engine == engine) m_engine = nullptr; });
    auto *client = m_engine->jsonRpcClient();
    client->registerNotificationHandler(this, "Timekey", "notificationReceived");
    // Command IDs are local to a client. Disconnect replies along with the engine.
    connect(client, &JsonRpcClient::responseReceived, this, [this](int commandId, const QVariantMap &response) {
        if (commandId == m_prepareCommandId) {
            if (m_prepareStep == PrepareStep::Start)
                prepareStartResponse(response);
            else
                prepareStatusResponse(response);
        } else if (commandId == m_statusCommandId) {
            finishRefresh(response.value("status").toMap());
        } else if (commandId == m_operationCommandId) {
            operationResponse(response);
        }
    });
    connect(client, &JsonRpcClient::commandFailed, this, [this](int commandId, const QString &error) {
        if (commandId == m_prepareCommandId)
            finishPrepare({}, error.isEmpty() ? tr("Timekey could not prepare the request.") : error);
        else if (commandId == m_statusCommandId)
            finishRefresh({});
    });
    connect(client, &JsonRpcClient::authenticatedChanged, this, [this] {
        if (m_engine->jsonRpcClient()->authenticated())
            refresh();
        else {
            finishRefresh({});
            if (m_prepareCommandId != -1)
                finishPrepare({}, tr("The gateway is no longer authenticated."));
        }
    });
    connect(client, &JsonRpcClient::connectedChanged, this, [this](bool connected) {
        if (!connected) {
            finishRefresh({});
            if (m_prepareCommandId != -1)
                finishPrepare({}, tr("The gateway disconnected."));
            else if (m_busy) {
                m_operationCommandId = -1;
                m_busy = false;
                emit busyChanged();
            }
        }
    });
    connect(client, &JsonRpcClient::currentHostChanged, this, [this] {
        if (m_prepareCommandId != -1)
            finishPrepare({}, tr("The gateway changed while preparing remote access."));
    });
    refresh();
}

void TimekeyManager::refresh()
{
    if (!m_engine || !m_engine->jsonRpcClient()->authenticated()
            || !m_engine->jsonRpcClient()->experiences().contains("Timekey"))
        return;
    m_statusCommandId = m_engine->jsonRpcClient()->sendCommand("Timekey.GetStatus");
    if (!m_loading) {
        m_loading = true;
        emit loadingChanged();
    }
}

void TimekeyManager::prepareSupportRequest(const QString &name, const QString &email)
{
    if (m_busy) {
        emit supportRequestPrepared({}, tr("A Timekey operation is already in progress."));
        return;
    }
    if (!m_engine || !m_engine->jsonRpcClient()->connected()
            || !m_engine->jsonRpcClient()->authenticated()
            || !m_engine->jsonRpcClient()->experiences().contains("Timekey")) {
        emit supportRequestPrepared({}, tr("Timekey is unavailable."));
        return;
    }
    const QString trimmedEmail = email.trimmed();
    QString contact = QStringLiteral("%1 <%2>").arg(name.trimmed(), trimmedEmail);
    if (contact.toUtf8().size() > 256)
        contact = trimmedEmail;
    if (contact.toUtf8().size() > 256) {
        emit supportRequestPrepared({}, tr("The contact email is too long for Timekey."));
        return;
    }
    m_busy = true;
    m_prepareContact = contact;
    m_prepareStep = PrepareStep::Status;
    emit busyChanged();
    m_prepareTimer.start();
    requestPrepareStatus();
}

void TimekeyManager::requestPrepareStatus()
{
    m_prepareCommandId = m_engine->jsonRpcClient()->sendCommand("Timekey.GetStatus");
}

void TimekeyManager::finishPrepare(const QString &requestId, const QString &errorMessage)
{
    if (m_prepareCommandId == -1)
        return;
    m_prepareTimer.stop();
    m_prepareCommandId = -1;
    m_prepareContact.clear();
    m_busy = false;
    emit busyChanged();
    emit supportRequestPrepared(requestId, errorMessage);
}

void TimekeyManager::prepareStatusResponse(const QVariantMap &response)
{
    const QVariantMap status = response.value("status").toMap();
    setStatus(status);
    if (!status.value("available").toBool()) {
        finishPrepare({}, tr("Timekey is unavailable."));
        return;
    }
    const QString requestId = status.value("requestId").toString();
    if (status.value("remoteAccessEnabled").toBool() && !requestId.isEmpty()) {
        finishPrepare(requestId, {});
        return;
    }
    if (m_prepareStep == PrepareStep::Recheck) {
        finishPrepare({}, tr("The open Timekey request could not be identified."));
        return;
    }
    m_prepareStep = PrepareStep::Start;
    m_prepareCommandId = m_engine->jsonRpcClient()->sendCommand("Timekey.StartSupportRequest",
                                                              {{"description", QString()}, {"contact", m_prepareContact}});
}

void TimekeyManager::prepareStartResponse(const QVariantMap &response)
{
    const QString error = response.value("timekeyError").toString();
    const QString requestId = response.value("requestId").toString();
    if (error == "NoError" && !requestId.isEmpty()) {
        finishPrepare(requestId, {});
    } else if (error == "AlreadyOpen" || error == "NoError") {
        m_prepareStep = PrepareStep::Recheck;
        requestPrepareStatus();
    } else {
        const QString message = response.value("message").toString();
        finishPrepare({}, message.isEmpty() ? tr("Timekey could not prepare the request.") : message);
    }
}

void TimekeyManager::startSupportRequest(const QString &description, const QString &contact)
{
    if (!m_engine || m_busy)
        return;
    m_busy = true;
    emit busyChanged();
    m_operationCommandId = m_engine->jsonRpcClient()->sendCommand("Timekey.StartSupportRequest", {{"description", description}, {"contact", contact}});
}

void TimekeyManager::closeSupportRequest()
{
    if (!m_engine || m_busy)
        return;
    m_busy = true;
    emit busyChanged();
    m_operationCommandId = m_engine->jsonRpcClient()->sendCommand("Timekey.SetRemoteAccess", {{"enabled", false}});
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

void TimekeyManager::finishRefresh(const QVariantMap &status)
{
    m_statusCommandId = -1;
    const bool wasLoading = m_loading;
    m_loading = false;
    setStatus(status);
    if (wasLoading)
        emit loadingChanged();
}

void TimekeyManager::operationResponse(const QVariantMap &response)
{
    m_operationCommandId = -1;
    m_busy = false;
    emit busyChanged();
    if (response.value("timekeyError").toString() == "NoError") {
        emit operationSucceeded();
    } else {
        const QString message = response.value("message").toString();
        emit operationFailed(message.isEmpty() ? tr("The support request could not be updated.") : message);
    }
    refresh();
}
