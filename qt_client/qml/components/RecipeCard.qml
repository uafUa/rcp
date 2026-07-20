// SPDX-License-Identifier: GPL-3.0-only

import QtQuick
import QtQuick.Controls

Item {
    id: root

    signal activated()

    required property string recipeName
    property string category: ""
    property string difficulty: ""
    property string meta: ""
    property url thumbnailSource
    property bool hasPhoto: false

    implicitWidth: 300
    implicitHeight: 250

    Rectangle {
        id: card
        anchors.fill: parent
        radius: 18
        color: "#fffdf8"
        border.width: 1
        border.color: pointer.hovered ? "#d36d43" : "#ddd5c7"

        Behavior on border.color { ColorAnimation { duration: 140 } }

        Item {
            id: imageFrame
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            height: Math.max(116, parent.height * 0.57)
            clip: true

            Rectangle {
                anchors.fill: parent
                topLeftRadius: 18
                topRightRadius: 18
                gradient: Gradient {
                    GradientStop { position: 0; color: "#dbe7d6" }
                    GradientStop { position: 1; color: "#ead8bb" }
                }
            }

            Image {
                anchors.fill: parent
                source: root.thumbnailSource
                asynchronous: true
                cache: true
                fillMode: Image.PreserveAspectCrop
                visible: status === Image.Ready
            }

            Label {
                anchors.centerIn: parent
                visible: !root.thumbnailSource
                text: root.hasPhoto ? qsTr("Loading image...") : qsTr("No photograph")
                color: "#617166"
                font.pixelSize: 13
            }

            Rectangle {
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.margins: 12
                implicitWidth: categoryLabel.implicitWidth + 20
                implicitHeight: 28
                radius: 14
                color: "#e6f0e5"
                visible: root.category.length > 0

                Label {
                    id: categoryLabel
                    anchors.centerIn: parent
                    text: root.category
                    color: "#355544"
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }
            }
        }

        Column {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: imageFrame.bottom
            anchors.bottom: parent.bottom
            anchors.margins: 14
            spacing: 7

            Label {
                width: parent.width
                text: root.recipeName
                color: "#20362e"
                font.family: Theme.displayFontFamily
                font.pixelSize: 20
                font.weight: Font.DemiBold
                elide: Text.ElideRight
            }

            Label {
                width: parent.width
                text: root.meta
                color: "#657169"
                font.pixelSize: 12
                elide: Text.ElideRight
            }

            Label {
                width: parent.width
                text: root.difficulty.length > 0 ? root.difficulty : qsTr("Difficulty not set")
                color: "#b65d38"
                font.pixelSize: 12
                font.weight: Font.Medium
                elide: Text.ElideRight
            }
        }

        HoverHandler { id: pointer }
        TapHandler { onTapped: root.activated() }
    }
}
