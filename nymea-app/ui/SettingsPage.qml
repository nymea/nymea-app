// SPDX-License-Identifier: GPL-3.0-or-later

/* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * *
*
* Copyright (C) 2013 - 2024, nymea GmbH
* Copyright (C) 2024 - 2025, chargebyte austria GmbH
*
* This file is part of nymea-app.
*
* nymea-app is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* nymea-app is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU
* General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with nymea-app. If not, see <https://www.gnu.org/licenses/>.
*
* * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * * */

import QtQuick
import QtQuick.Controls
import QtQuick.Controls.Material
import QtQuick.Layouts
import Nymea
import NymeaApp.Utils
import "components"

Page {
    id: root
    header: NymeaHeader {
        text: qsTr("System settings")
        backButtonVisible: true
        onBackPressed: pageStack.pop()
    }

    Flickable {
        anchors.fill: parent
        contentHeight: layout.implicitHeight + app.margins
        clip: true

        GridLayout {
            id: layout
            property bool isGrid: columns > 1
            anchors { left: parent.left; top: parent.top; right: parent.right; margins: Style.smallMargins }
            columns: Math.max(1, Math.floor(parent.width / 300))
            rowSpacing: 0
            columnSpacing: 0

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/configure.svg"
                text: qsTr("General")
                subText: qsTr("Change system name and time zone")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                onClicked: pageStack.push(Qt.resolvedUrl("system/GeneralSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/account.svg"
                text: qsTr("User settings")
                subText: qsTr("Configure who can log in")
                visible: engine.jsonRpcClient.ensureServerVersion("4.2")
                         && engine.jsonRpcClient.authenticated
                onClicked: pageStack.push(Qt.resolvedUrl("system/UsersSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/connections/network-wifi.svg"
                text: qsTr("Networking")
                subText: qsTr("Configure the system's network connection")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.networkSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/NetworkSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/connections/network-vpn.svg"
                text: qsTr("Connection settings")
                subText: qsTr("Configure how applications can connect to this system")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.apiSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/ConnectionInterfacesPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/mqtt.svg"
                text: qsTr("MQTT broker")
                subText: qsTr("Configure the MQTT broker")
                visible: engine.jsonRpcClient.ensureServerVersion("1.11") && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.mqttSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/MqttBrokerSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/stock_website.svg"
                text: qsTr("Web server")
                subText: qsTr("Configure the web server")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                         && Configuration.webServerSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/WebServerSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/zigbee.svg"
                text: qsTr("ZigBee")
                subText: qsTr("Configure ZigBee networks")
                visible: engine.jsonRpcClient.ensureServerVersion("5.3") && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.zigbeeSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/zigbee/ZigbeeSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/z-wave.svg"
                text: qsTr("Z-Wave")
                subText: qsTr("Configure Z-Wave networks")
                visible: engine.jsonRpcClient.ensureServerVersion("6.1") && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.zwaveSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/zwave/ZWaveSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/modbus.svg"
                text: qsTr("Modbus RTU")
                subText: qsTr("Configure Modbus RTU master interfaces")
                visible: engine.jsonRpcClient.ensureServerVersion("5.6") && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.modbusSettingsEnabled
                onClicked: pageStack.push(Qt.resolvedUrl("system/ModbusRtuSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/plugin.svg"
                text: qsTr("Plugins")
                subText: qsTr("List and cofigure installed plugins")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) && Configuration.pluginSettingsEnabled
                onClicked:pageStack.push(Qt.resolvedUrl("system/PluginsPage.qml"))
            }


            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/dashboard.svg"
                text: qsTr("EV Dash")
                subText: qsTr("Dashboard settings")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) &&
                         (engine.jsonRpcClient.experiences.hasOwnProperty("EvDash"))
                onClicked:pageStack.push(Qt.resolvedUrl("system/EvDashSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/key.svg"
                text: qsTr("RFID charging")
                subText: qsTr("Manage RFID tags for charger authorization")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin) &&
                         engine.jsonRpcClient.experiences.hasOwnProperty("Rfid")
                onClicked: pageStack.push(Qt.resolvedUrl("system/RfidSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/support.svg"
                text: qsTr("Remote support")
                subText: qsTr("Start or end a remote support request")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                         && engine.jsonRpcClient.experiences.hasOwnProperty("Timekey")
                onClicked: pageStack.push(Qt.resolvedUrl("system/TimekeySettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/sdk.svg"
                text: qsTr("Developer tools")
                subText: qsTr("Access tools for debugging and error reporting")
                visible: settings.showHiddenOptions && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                onClicked: pageStack.push(Qt.resolvedUrl("system/DeveloperTools.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/system-update.svg"
                text: qsTr("System update")
                subText: qsTr("Update your %1 system").arg(Configuration.systemName)
                visible: engine.systemController.updateManagementAvailable &&
                         NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                onClicked: pageStack.push(Qt.resolvedUrl("system/SystemUpdatePage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/logs.svg"
                text: qsTr("Log viewer")
                subText: qsTr("View system log")
                visible: NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                onClicked: {
                    if (engine.jsonRpcClient.ensureServerVersion("8.0")) {
                        pageStack.push(Qt.resolvedUrl("system/LogViewerPage.qml"))
                    } else {
                        pageStack.push(Qt.resolvedUrl("system/LogViewerPagePre18.qml"))
                    }
                }
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/backup.svg"
                text: qsTr("Backup")
                subText: qsTr("Manage system configuration backup")
                visible: engine.jsonRpcClient.ensureServerVersion("9.0") && NymeaUtils.hasPermissionScope(engine.jsonRpcClient.permissions, UserInfo.PermissionScopeAdmin)
                onClicked:pageStack.push(Qt.resolvedUrl("system/BackupSettingsPage.qml"))
            }

            SettingsTile {
                Layout.fillWidth: true
                iconSource: "qrc:/icons/info.svg"
                text: qsTr("About %1").arg(Configuration.systemName)
                subText: qsTr("Find server UUID and versions")
                onClicked: pageStack.push(Qt.resolvedUrl("system/AboutNymeaPage.qml"))
            }
        }
    }
}
