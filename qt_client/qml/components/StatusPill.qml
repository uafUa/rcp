// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import QtQuick.Controls

Rectangle {
    id: root

    property string connectionStatus: "Idle"
    readonly property bool healthy: connectionStatus === "Connected"
    readonly property bool working: connectionStatus === "Connecting"
                                    || connectionStatus === "Retrying"

    implicitWidth: stateLabel.implicitWidth + 34
    implicitHeight: 30
    radius: 15
    color: healthy ? "#d8ead9" : working ? "#f6dfb8" : "#ead8d1"
    border.width: 1
    border.color: healthy ? "#7ea681" : working ? "#d19a48" : "#b98677"

    Row {
        anchors.centerIn: parent
        spacing: 8

        Rectangle {
            anchors.verticalCenter: parent.verticalCenter
            width: 8
            height: 8
            radius: 4
            color: root.healthy ? "#3f7651" : root.working ? "#b97419" : "#965c4f"
        }

        Label {
            id: stateLabel
            anchors.verticalCenter: parent.verticalCenter
            text: root.connectionStatus
            color: "#263b33"
            font.pixelSize: 12
            font.weight: Font.DemiBold
        }
    }
}
