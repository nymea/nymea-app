// SPDX-License-Identifier: GPL-3.0-or-later

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import Nymea
import Nymea.Timekey

import "../components"

SettingsPageBase {
    id: root
    title: qsTr("Remote support")
    busy: timekeyManager.loading || timekeyManager.busy

    function requestState(state) {
        switch (state) {
        case "announcing": return qsTr("Waiting for a supporter")
        case "open": return qsTr("Ready for a supporter")
        case "taken": return qsTr("Supporter connected")
        default: return qsTr("Checking request")
        }
    }

    TimekeyManager {
        id: timekeyManager
        engine: _engine
        onOperationFailed: (message) => {
            var popup = Qt.createComponent(Qt.resolvedUrl("../components/ErrorDialog.qml"))
                            .createObject(root, {text: message || qsTr("The support request could not be updated.")})
            popup.open()
        }
    }

    Label {
        Layout.fillWidth: true
        Layout.margins: app.margins
        wrapMode: Text.WordWrap
        visible: !timekeyManager.loading
        text: !timekeyManager.status.available
              ? qsTr("Timekey is unavailable on this system.")
              : timekeyManager.status.remoteAccessEnabled
                  ? qsTr("A remote support request is running.")
                  : qsTr("Start a request to allow a supporter to connect to this system.")
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: app.margins
        Layout.rightMargin: app.margins
        spacing: app.margins
        visible: timekeyManager.status.available && !timekeyManager.status.remoteAccessEnabled

        TextField {
            id: descriptionField
            Layout.fillWidth: true
            placeholderText: qsTr("Problem description (optional)")
            maximumLength: 500
        }

        TextField {
            id: contactField
            Layout.fillWidth: true
            placeholderText: qsTr("Contact details (optional)")
            maximumLength: 256
        }

        Button {
            text: qsTr("Start support request")
            enabled: !timekeyManager.busy
            onClicked: timekeyManager.startSupportRequest(descriptionField.text, contactField.text)
        }
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.leftMargin: app.margins
        Layout.rightMargin: app.margins
        spacing: app.margins
        visible: timekeyManager.status.remoteAccessEnabled

        Label {
            Layout.fillWidth: true
            text: qsTr("Status: %1").arg(root.requestState(timekeyManager.status.requestState))
            wrapMode: Text.WordWrap
        }

        Label {
            Layout.fillWidth: true
            text: qsTr("Request ID: %1").arg(timekeyManager.status.requestId)
            wrapMode: Text.WrapAnywhere
        }

        Label {
            Layout.fillWidth: true
            visible: Number(timekeyManager.status.expires) > 0
            text: qsTr("Expires: %1").arg(new Date(Number(timekeyManager.status.expires) * 1000).toLocaleString())
            wrapMode: Text.WordWrap
        }

        Button {
            text: qsTr("End support request")
            enabled: !timekeyManager.busy
            onClicked: timekeyManager.closeSupportRequest()
        }
    }
}
