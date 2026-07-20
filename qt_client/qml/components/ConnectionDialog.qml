// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Dialog {
    id: root

    property alias endpoint: endpointField.text
    signal saveRequested(string endpoint)

    parent: Overlay.overlay
    anchors.centerIn: parent
    width: Math.min(parent ? parent.width - 32 : 520, 520)
    modal: true
    focus: true
    closePolicy: Popup.CloseOnEscape
    padding: 0

    onOpened: {
        endpointField.selectAll()
        endpointField.forceActiveFocus()
    }

    background: Rectangle {
        radius: 20
        color: "#fffdf8"
        border.width: 1
        border.color: "#d8cfc0"
    }

    contentItem: ColumnLayout {
        spacing: 16

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: 84
            topLeftRadius: 20
            topRightRadius: 20
            color: "#1f4538"

            Column {
                anchors.left: parent.left
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: 24
                spacing: 4

                Label {
                    text: qsTr("Home-core connection")
                    color: "#fffaf0"
                    font.family: Theme.displayFontFamily
                    font.pixelSize: 23
                    font.weight: Font.DemiBold
                }
                Label {
                    text: qsTr("This field intentionally exercises the modal + keyboard case.")
                    color: "#bdd2c7"
                    font.pixelSize: 12
                }
            }
        }

        Label {
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            text: qsTr("Server address")
            color: "#2c4037"
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        TextField {
            id: endpointField
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.preferredHeight: 50
            placeholderText: "http://127.0.0.1:50051"
            inputMethodHints: Qt.ImhUrlCharactersOnly | Qt.ImhNoAutoUppercase
            selectByMouse: true
            color: "#20362e"
            font.pixelSize: 15
            background: Rectangle {
                radius: 12
                color: "#f7f3ea"
                border.width: endpointField.activeFocus ? 2 : 1
                border.color: endpointField.activeFocus ? "#d36d43" : "#cfc6b6"
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: 24
            Layout.rightMargin: 24
            Layout.bottomMargin: 24
            spacing: 10

            Item { Layout.fillWidth: true }

            Button {
                text: qsTr("Cancel")
                onClicked: root.close()
                background: Rectangle {
                    radius: 12
                    color: "#eee7db"
                }
            }

            Button {
                id: saveButton
                text: qsTr("Save and reconnect")
                onClicked: {
                    root.saveRequested(endpointField.text)
                    root.close()
                }
                contentItem: Label {
                    text: saveButton.text
                    color: "white"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    font.weight: Font.DemiBold
                }
                background: Rectangle {
                    radius: 12
                    color: "#d36d43"
                }
            }
        }
    }
}
