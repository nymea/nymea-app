// SPDX-License-Identifier: GPL-3.0-or-later
#ifndef TIMEKEYMANAGER_H
#define TIMEKEYMANAGER_H

#include <QObject>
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
    ~TimekeyManager() override;
    Engine *engine() const;
    void setEngine(Engine *engine);
    QVariantMap status() const;
    bool loading() const;
    bool busy() const;
    Q_INVOKABLE void refresh();
    Q_INVOKABLE void startSupportRequest(const QString &description, const QString &contact);
    Q_INVOKABLE void closeSupportRequest();

signals:
    void engineChanged();
    void statusChanged();
    void loadingChanged();
    void busyChanged();
    void operationFailed(const QString &message);

private slots:
    void notificationReceived(const QVariantMap &data);
    void getStatusResponse(int commandId, const QVariantMap &response);
    void operationResponse(int commandId, const QVariantMap &response);

private:
    void setStatus(const QVariantMap &status);
    Engine *m_engine = nullptr;
    QVariantMap m_status;
    bool m_loading = false;
    bool m_busy = false;
};

#endif
