// SPDX-License-Identifier: GPL-3.0-or-later
#ifndef TIMEKEYMANAGER_H
#define TIMEKEYMANAGER_H

#include <QObject>
#include <QTimer>
#include <QVariantMap>
#include "engine.h"

class TimekeyManager : public QObject
{
    Q_OBJECT
    Q_PROPERTY(Engine *engine READ engine WRITE setEngine NOTIFY engineChanged)
    Q_PROPERTY(QVariantMap status READ status NOTIFY statusChanged)
    Q_PROPERTY(bool loading READ loading NOTIFY loadingChanged)
    Q_PROPERTY(bool busy READ busy NOTIFY busyChanged)

public:
    explicit TimekeyManager(QObject *parent = nullptr);
    TimekeyManager(int prepareTimeoutMs, QObject *parent);
    ~TimekeyManager() override;
    Engine *engine() const;
    void setEngine(Engine *engine);
    QVariantMap status() const;
    bool loading() const;
    bool busy() const;
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void startSupportRequest(const QString &description, const QString &contact);
    Q_INVOKABLE void closeSupportRequest();
    Q_INVOKABLE void prepareSupportRequest(const QString &name, const QString &email);

signals:
    void engineChanged();
    void statusChanged();
    void loadingChanged();
    void busyChanged();
    void operationSucceeded();
    void operationFailed(const QString &message);
    void supportRequestPrepared(const QString &requestId, const QString &errorMessage);

private slots:
    void notificationReceived(const QVariantMap &data);

private:
    void finishRefresh(const QVariantMap &status);
    void operationResponse(const QVariantMap &response);
    void prepareStatusResponse(const QVariantMap &response);
    void prepareStartResponse(const QVariantMap &response);

    void setStatus(const QVariantMap &status);
    void requestPrepareStatus();
    void finishPrepare(const QString &requestId, const QString &errorMessage);
    Engine *m_engine = nullptr;
    QVariantMap m_status;
    bool m_loading = false;
    bool m_busy = false;
    int m_prepareCommandId = -1;
    int m_statusCommandId = -1;
    int m_operationCommandId = -1;
    enum class PrepareStep { Status, Start, Recheck };
    PrepareStep m_prepareStep = PrepareStep::Status;
    QString m_prepareContact;
    QTimer m_prepareTimer;
};

#endif
