// SPDX-License-Identifier: GPL-3.0-or-later
#ifndef TIMEKEY_TEST_ENGINE_H
#define TIMEKEY_TEST_ENGINE_H

#include <QObject>
#include "jsonrpc/jsonrpcclient.h"

class Engine : public QObject
{
    Q_OBJECT
public:
    explicit Engine(QObject *parent = nullptr) : QObject(parent) {}
    JsonRpcClient *jsonRpcClient() { return &m_client; }
private:
    JsonRpcClient m_client;
};

#endif
