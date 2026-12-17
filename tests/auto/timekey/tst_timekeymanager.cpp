// SPDX-License-Identifier: GPL-3.0-or-later
#include <QSignalSpy>
#include <QtTest>

#include "timekeymanager.h"

class TestTimekeyManager : public QObject
{
    Q_OBJECT
private slots:
    void shouldOnlyConfirmSuccessfulStartAndClose()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy succeeded(&manager, &TimekeyManager::operationSucceeded);
        QSignalSpy failed(&manager, &TimekeyManager::operationFailed);

        const QString description = "First line\nSecond line";
        const QString contact = "Ada <ada@example.org>";
        manager.startSupportRequest(description, contact);
        QCOMPARE(client->requests.last().params.value("description").toString(), description);
        QCOMPARE(client->requests.last().params.value("contact").toString(), contact);
        client->reply(client->requests.last(), {{"timekeyError", "Unavailable"}});
        QCOMPARE(failed.count(), 1);
        QVERIFY(succeeded.isEmpty());

        manager.startSupportRequest(description, contact);
        client->reply(client->requests.last(), {{"timekeyError", "NoError"}});
        QCOMPARE(succeeded.count(), 1);
        manager.closeSupportRequest();
        QCOMPARE(client->requests.last().method, QString("Timekey.SetRemoteAccess"));
        client->reply(client->requests.last(), {{"timekeyError", "NoError"}});
        QCOMPARE(succeeded.count(), 2);
    }

    void shouldCreateRequestWithContact()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada Lovelace", "ada@example.org");
        const auto statusRequest = client->requests.last();
        QCOMPARE(statusRequest.method, QString("Timekey.GetStatus"));
        client->reply(statusRequest, {{"status", QVariantMap{{"available", true}, {"remoteAccessEnabled", false}}}});
        const auto startRequest = client->requests.last();
        QCOMPARE(startRequest.method, QString("Timekey.StartSupportRequest"));
        QCOMPARE(startRequest.params.value("contact").toString(), QString("Ada Lovelace <ada@example.org>"));
        QVERIFY(startRequest.params.value("description").toString().isEmpty());
        client->reply(startRequest, {{"timekeyError", "NoError"}, {"requestId", "request-1"}});
        QCOMPARE(prepared.count(), 1);
        QCOMPARE(prepared.first().at(0).toString(), QString("request-1"));
        QVERIFY(prepared.first().at(1).toString().isEmpty());
    }

    void shouldReuseManagedRequest()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("New Name", "new@example.org");
        client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}, {"remoteAccessEnabled", true}, {"requestId", "existing"}}}});
        QCOMPARE(prepared.count(), 1);
        QCOMPARE(prepared.first().at(0).toString(), QString("existing"));
        QCOMPARE(client->requests.size(), 2); // Initial refresh and preparation status only.
    }

    void shouldRecheckAfterAlreadyOpen()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}}}});
        client->reply(client->requests.last(), {{"timekeyError", "AlreadyOpen"}});
        QCOMPARE(client->requests.last().method, QString("Timekey.GetStatus"));
        client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}, {"remoteAccessEnabled", true}, {"requestId", "raced"}}}});
        QCOMPARE(prepared.count(), 1);
        QCOMPARE(prepared.first().at(0).toString(), QString("raced"));
    }

    void shouldIgnoreRepliesFromReplacedEngine()
    {
        Engine first, second;
        auto *oldClient = first.jsonRpcClient();
        auto *newClient = second.jsonRpcClient();
        for (auto *client : {oldClient, newClient}) {
            client->setConnected(true);
            client->setAuthenticated(true);
        }
        TimekeyManager manager;
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);
        manager.setEngine(&first);
        manager.prepareSupportRequest("Ada", "ada@example.org");
        manager.setEngine(&second);
        QCOMPARE(prepared.count(), 1);
        QVERIFY(!prepared.takeFirst().at(1).toString().isEmpty());
        manager.prepareSupportRequest("Ada", "ada@example.org");
        QCOMPARE(oldClient->requests.last().id, newClient->requests.last().id);

        const QVariantMap available{{"status", QVariantMap{{"available", true}}}};
        oldClient->reply(oldClient->requests.first(), available);
        oldClient->reply(oldClient->requests.last(), available);
        QVERIFY(manager.loading());
        QVERIFY(manager.status().isEmpty());
        QCOMPARE(newClient->requests.size(), 2);
        QVERIFY(prepared.isEmpty());

        newClient->reply(newClient->requests.first(), available);
        newClient->reply(newClient->requests.last(), available);
        QCOMPARE(newClient->requests.last().method, QString("Timekey.StartSupportRequest"));
        newClient->reply(newClient->requests.last(), {{"timekeyError", "NoError"}, {"requestId", "second"}});
        QCOMPARE(prepared.count(), 1);
        QCOMPARE(prepared.first().first().toString(), QString("second"));
    }

    void shouldIgnoreStartResponseFromReplacedEngine()
    {
        Engine first, second;
        TimekeyManager manager;
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);
        for (auto *engine : {&first, &second}) {
            auto *client = engine->jsonRpcClient();
            client->setConnected(true);
            client->setAuthenticated(true);
            manager.setEngine(engine);
            manager.prepareSupportRequest("Ada", "ada@example.org");
            client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}}}});
            QCOMPARE(client->requests.last().method, QString("Timekey.StartSupportRequest"));
        }
        QCOMPARE(prepared.count(), 1);
        auto *oldClient = first.jsonRpcClient();
        auto *newClient = second.jsonRpcClient();
        QCOMPARE(oldClient->requests.last().id, newClient->requests.last().id);
        oldClient->reply(oldClient->requests.last(), {{"timekeyError", "NoError"}, {"requestId", "old"}});
        QVERIFY(manager.busy());
        QCOMPARE(prepared.count(), 1);
        newClient->reply(newClient->requests.last(), {{"timekeyError", "NoError"}, {"requestId", "new"}});
        QCOMPARE(prepared.count(), 2);
        QCOMPARE(prepared.last().first().toString(), QString("new"));
    }

    void shouldStopLoadingWhenEngineIsRemoved()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QVERIFY(manager.loading());
        QSignalSpy loading(&manager, &TimekeyManager::loadingChanged);
        manager.setEngine(nullptr);
        QVERIFY(!manager.loading());
        QCOMPARE(loading.count(), 1);
        client->reply(client->requests.first(), {{"status", QVariantMap{{"available", true}}}});
        QVERIFY(manager.status().isEmpty());
    }

    void shouldClearStatusOnRefreshFailure()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        client->reply(client->requests.first(), {{"status", QVariantMap{{"available", true}, {"remoteAccessEnabled", true}}}});
        QVERIFY(manager.status().value("remoteAccessEnabled").toBool());
        manager.refresh();
        QSignalSpy loading(&manager, &TimekeyManager::loadingChanged);
        QSignalSpy status(&manager, &TimekeyManager::statusChanged);
        const auto pending = client->requests.last();
        emit client->commandFailed(pending.id, "Permission denied");
        QVERIFY(manager.status().isEmpty());
        QVERIFY(!manager.loading());
        client->reply(pending, {});
        QCOMPARE(loading.count(), 1);
        QCOMPARE(status.count(), 1);
    }

    void shouldFailOnceOnDisconnect()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        const auto pending = client->requests.last();
        client->setConnected(false);
        client->reply(pending, {{"status", QVariantMap{{"available", true}}}});
        QCOMPARE(prepared.count(), 1);
        QVERIFY(prepared.first().at(0).toString().isEmpty());
        QVERIFY(!manager.busy());
    }

    void shouldReportRequestErrorWithoutRetrying()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}}}});
        client->reply(client->requests.last(), {{"timekeyError", "PolicyViolation"}, {"message", "Shell access refused"}});
        QCOMPARE(prepared.count(), 1);
        QVERIFY(prepared.first().at(0).toString().isEmpty());
        QCOMPARE(prepared.first().at(1).toString(), QString("Shell access refused"));
        QVERIFY(!manager.busy());
    }

    void shouldUseEmailWhenContactExceedsLimit()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);

        const QString longName(250, QChar('x'));
        manager.prepareSupportRequest(longName, "ada@example.org");
        client->reply(client->requests.last(), {{"status", QVariantMap{{"available", true}}}});
        QCOMPARE(client->requests.last().params.value("contact").toString(), QString("ada@example.org"));
    }

    void shouldReportTransportFailureOnce()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        const auto pending = client->requests.last();
        emit client->commandFailed(pending.id, "Permission denied");
        client->reply(pending, {{"status", QVariantMap{{"available", true}}}});
        QCOMPARE(prepared.count(), 1);
        QCOMPARE(prepared.first().at(1).toString(), QString("Permission denied"));
    }

    void shouldTimeOutWithoutStartingRequest()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager(1, nullptr);
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        QVERIFY(prepared.wait(100));
        QVERIFY(prepared.first().at(0).toString().isEmpty());
        QVERIFY(!manager.busy());
    }

    void shouldDiscardReplyAfterHostChange()
    {
        Engine engine;
        auto *client = engine.jsonRpcClient();
        client->setConnected(true);
        client->setAuthenticated(true);
        TimekeyManager manager;
        manager.setEngine(&engine);
        QSignalSpy prepared(&manager, &TimekeyManager::supportRequestPrepared);

        manager.prepareSupportRequest("Ada", "ada@example.org");
        const auto pending = client->requests.last();
        emit client->currentHostChanged();
        client->reply(pending, {{"status", QVariantMap{{"available", true}}}});
        QCOMPARE(prepared.count(), 1);
        QVERIFY(prepared.first().at(0).toString().isEmpty());
        QVERIFY(!manager.busy());
    }
};

QTEST_GUILESS_MAIN(TestTimekeyManager)
#include "tst_timekeymanager.moc"
