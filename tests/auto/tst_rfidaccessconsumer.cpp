// SPDX-License-Identifier: GPL-3.0-or-later

#include <QtTest>

#include "types/paramtype.h"
#include "rfidmanager.h"

class TestRfidAccessConsumer : public QObject
{
    Q_OBJECT

private slots:
    void optionalStateAssociation();
    void enrollmentCancellationReason();
};

void TestRfidAccessConsumer::optionalStateAssociation()
{
    ParamType setting;
    QVERIFY(setting.stateTypeId().isNull());

    const QUuid stateTypeId = QUuid::createUuid();
    setting.setStateTypeId(stateTypeId);
    QCOMPARE(setting.property("stateTypeId").toUuid(), stateTypeId);
}

void TestRfidAccessConsumer::enrollmentCancellationReason()
{
    RfidManager manager;
    QSignalSpy canceled(&manager, &RfidManager::enrollmentCanceled);
    const QUuid enrollmentId = QUuid::createUuid();
    const QUuid thingId = QUuid::createUuid();
    const QVariantMap notification = {
        {"notification", "Rfid.EnrollmentCanceled"},
        {"params", QVariantMap{{"enrollmentId", enrollmentId},
                                 {"thingId", thingId},
                                 {"reason", "modeChanged"}}}
    };

    QVERIFY(QMetaObject::invokeMethod(&manager, "notificationReceived", Q_ARG(QVariantMap, notification)));
    QCOMPARE(canceled.count(), 1);
    QCOMPARE(canceled.takeFirst(), QVariantList({enrollmentId, thingId, QStringLiteral("modeChanged")}));
}

QTEST_GUILESS_MAIN(TestRfidAccessConsumer)
#include "tst_rfidaccessconsumer.moc"
