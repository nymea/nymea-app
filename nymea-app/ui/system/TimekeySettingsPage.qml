// SPDX-License-Identifier: GPL-3.0-or-later

import QtCore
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

    readonly property bool available: !!timekeyManager.status.available
    readonly property bool accessEnabled: !!timekeyManager.status.remoteAccessEnabled
    readonly property string requestId: timekeyManager.status.requestId || ""
    readonly property double expires: Number(timekeyManager.status.expires || 0)

    readonly property string hostId: _engine && _engine.jsonRpcClient.currentHost
                                     ? _engine.jsonRpcClient.currentHost.uuid : ""

    Settings {
        id: requestCache
    }

    Component.onCompleted: {
        // Share the overlay's contact details, but keep its email draft separate.
        requestCache.category = root.hostId
        if (!requestCache.category)
            return
        nameField.text = requestCache.value("supportRequestName", "")
        emailField.text = requestCache.value("supportRequestEmail", "")
        descriptionField.text = requestCache.value("timekeyDescription", "")
    }

    function saveDraftField(key, value) {
        if (requestCache.category)
            requestCache.setValue(key, value)
    }

    function clearDescription() {
        descriptionField.clear()
        requestCache.sync()
    }

    function commitDraft() {
        if (nameField.activeFocus || emailField.activeFocus || descriptionField.activeFocus)
            Qt.inputMethod.commit()
        requestCache.sync()
    }

    StackView.onDeactivating: commitDraft()
    Connections {
        target: Qt.application
        function onStateChanged() {
            if (Qt.application.state !== Qt.ApplicationActive)
                root.commitDraft()
        }
    }

    // KeyboardLoader already shrinks the page. Reserve only the remaining overlap.
    formFlickable.anchors.bottomMargin: {
        const rect = Qt.inputMethod.keyboardRectangle
        const height = root.contentItem.height
        if (!Qt.inputMethod.visible || rect.width <= 0 || rect.height <= 0)
            return 0
        const top = root.contentItem.mapToItem(null, 0, 0)
        if (rect.x >= top.x + root.contentItem.width || rect.x + rect.width <= top.x
                || rect.y + rect.height <= top.y)
            return 0
        return Math.max(0, Math.min(height, top.y + height - rect.y))
    }

    function revealInput() {
        const view = root.formFlickable
        const field = descriptionField.activeFocus ? descriptionField
                    : emailField.activeFocus ? emailField : nameField.activeFocus ? nameField : null
        if (!field || !root.visible || view.moving || view.height <= 0)
            return
        const rect = field === descriptionField ? field.cursorRectangle : Qt.rect(0, 0, field.width, field.height)
        const y = field.mapToItem(view.contentItem, rect.x, rect.y).y
        const margin = Math.min(Style.margins, Math.max(0, (view.height - rect.height) / 2))
        const offset = Math.min(y - margin, Math.max(view.contentY, y + rect.height + margin - view.height))
        view.contentY = Math.max(0, Math.min(offset, view.contentHeight - view.height))
    }

    Connections {
        target: root.formFlickable
        function onHeightChanged() { Qt.callLater(root.revealInput) }
        function onWidthChanged() { Qt.callLater(root.revealInput) }
        function onContentHeightChanged() { Qt.callLater(root.revealInput) }
    }

    function requestState(state) {
        switch (state) {
        case "announcing": return qsTr("Waiting for a supporter")
        case "open": return qsTr("Ready for a supporter")
        case "taken": return qsTr("Supporter connected")
        default: return qsTr("Remote access is on")
        }
    }

    TimekeyManager {
        id: timekeyManager
        engine: root.hostId && root.hostId === requestCache.category ? _engine : null
        onOperationSucceeded: root.clearDescription()
        onStatusChanged: {
            if (status.remoteAccessEnabled)
                root.clearDescription()
        }
        onOperationFailed: (message) => {
            var popup = errorDialog.createObject(root, {text: message || qsTr("The support request could not be updated.")})
            popup.open()
        }
    }

    Component {
        id: errorDialog
        ErrorDialog {}
    }

    ColumnLayout {
        Layout.fillWidth: true
        Layout.margins: app.margins
        spacing: app.margins
        visible: !timekeyManager.loading || root.available || root.accessEnabled
        enabled: !root.busy

        RowLayout {
            Layout.fillWidth: true
            spacing: app.margins

            ColorIcon {
                Layout.preferredWidth: Style.iconSize * 1.5
                Layout.preferredHeight: Layout.preferredWidth
                name: "support"
                color: root.accessEnabled ? Style.accentColor : Style.iconColor
            }

            Label {
                Layout.fillWidth: true
                font: Style.bigFont
                wrapMode: Text.WordWrap
                text: root.accessEnabled ? root.requestState(timekeyManager.status.requestState)
                      : root.available ? qsTr("Remote access is off") : qsTr("Remote support unavailable")
            }
        }

        Label {
            Layout.fillWidth: true
            wrapMode: Text.WordWrap
            text: root.accessEnabled
                  ? qsTr("Closing the support line ends remote access to this device and closes the support request.")
                  : root.available
                    ? qsTr("Starting a request opens a support line to this device so the manufacturer’s support team can connect and help you.")
                    : qsTr("Check your connection to the gateway and try again.")
        }

        Button {
            Layout.fillWidth: true
            visible: !root.available && !root.accessEnabled
            text: qsTr("Try again")
            onClicked: timekeyManager.refresh()
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: app.margins
            visible: root.available && !root.accessEnabled

            TextField {
                id: nameField
                Layout.fillWidth: true
                placeholderText: qsTr("Your name")
                onTextChanged: root.saveDraftField("supportRequestName", text)
                onActiveFocusChanged: Qt.callLater(root.revealInput)
                onAccepted: emailField.forceActiveFocus()
            }

            TextField {
                id: emailField
                Layout.fillWidth: true
                placeholderText: qsTr("Email address")
                inputMethodHints: Qt.ImhEmailCharactersOnly
                validator: RegularExpressionValidator { regularExpression: /\w+([-+.']\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*/ }
                onTextChanged: root.saveDraftField("supportRequestEmail", text)
                onActiveFocusChanged: Qt.callLater(root.revealInput)
                onAccepted: descriptionField.forceActiveFocus()
            }

            Label {
                Layout.fillWidth: true
                visible: emailField.text.length > 0 && !emailField.acceptableInput
                text: qsTr("Please enter a valid email address.")
                color: Style.red
                wrapMode: Text.WordWrap
            }

            TextArea {
                id: descriptionField
                Layout.fillWidth: true
                Layout.preferredHeight: Math.max(metrics.height * 6 + topPadding + bottomPadding, implicitHeight)
                placeholderText: qsTr("Describe the problem")
                textFormat: TextEdit.PlainText
                wrapMode: TextEdit.Wrap
                onTextChanged: root.saveDraftField("timekeyDescription", text)
                onActiveFocusChanged: Qt.callLater(root.revealInput)
                onCursorRectangleChanged: Qt.callLater(root.revealInput)

                FontMetrics {
                    id: metrics
                    font: descriptionField.font
                }
            }

            Label {
                Layout.fillWidth: true
                visible: descriptionField.length > 500
                text: qsTr("Please shorten the description to 500 characters or fewer.")
                color: Style.red
                wrapMode: Text.WordWrap
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Start support request")
                enabled: nameField.text.trim() !== "" && emailField.acceptableInput
                         && descriptionField.text.trim() !== "" && descriptionField.length <= 500
                onClicked: {
                    root.commitDraft()
                    Qt.inputMethod.hide()
                    if (enabled)
                        timekeyManager.startSupportRequest(descriptionField.text.trim(),
                                                         nameField.text.trim() + " <" + emailField.text + ">")
                }
            }
        }

        ColumnLayout {
            Layout.fillWidth: true
            spacing: app.margins
            visible: root.accessEnabled

            Label {
                visible: root.requestId !== ""
                text: qsTr("Request ID")
                color: Style.accentColor
            }

            RowLayout {
                Layout.fillWidth: true
                visible: root.requestId !== ""

                Label {
                    Layout.fillWidth: true
                    text: root.requestId
                    textFormat: Text.PlainText
                    wrapMode: Text.WrapAnywhere
                }

                ToolButton {
                    icon.source: "qrc:/icons/edit-copy.svg"
                    Accessible.name: qsTr("Copy request ID")
                    onClicked: {
                        PlatformHelper.toClipBoard(root.requestId)
                        ToolTip.show(qsTr("ID copied to clipboard"), 1000)
                    }
                }
            }

            Label {
                Layout.fillWidth: true
                visible: root.expires > 0
                text: qsTr("Expires: %1").arg(new Date(root.expires * 1000).toLocaleString(Qt.locale(), Locale.ShortFormat))
                wrapMode: Text.WordWrap
            }

            Button {
                Layout.fillWidth: true
                text: qsTr("Close support line")
                onClicked: timekeyManager.closeSupportRequest()
            }
        }
    }
}
