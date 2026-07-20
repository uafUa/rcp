// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
    id: root

    required property var backend
    required property bool compact
    signal sectionRequested(string section)
    signal documentRequested()

    readonly property var importer: backend.recipeImport
    readonly property int inset: compact ? 14 : 28

    Rectangle {
        anchors.fill: parent
        color: "#f4f0e7"
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 72 : 90
            color: "transparent"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.inset
                anchors.rightMargin: root.inset
                spacing: 12

                ToolButton {
                    visible: root.compact
                    text: qsTr("Back")
                    onClicked: root.sectionRequested("recipes")
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 1
                    Label {
                        text: qsTr("Import workshop")
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: root.compact ? 25 : 32
                        font.weight: Font.DemiBold
                    }
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Inspect changes before they reach the home server")
                        visible: !root.compact
                        color: "#67736c"
                        font.pixelSize: 12
                    }
                }

                Button {
                    id: chooseButton
                    text: root.importer.hasPreview ? qsTr("Choose another")
                                                    : qsTr("Choose file")
                    enabled: !root.importer.busy
                    onClicked: root.documentRequested()
                    contentItem: Label {
                        text: chooseButton.text
                        color: "#fffaf2"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.weight: Font.DemiBold
                    }
                    background: Rectangle {
                        radius: 12
                        color: chooseButton.enabled ? "#1f4538" : "#8a9992"
                    }
                }
            }
        }

        ScrollView {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: availableWidth
            clip: true

            ColumnLayout {
                width: scroll.availableWidth
                spacing: 14

                Item { Layout.preferredHeight: 1 }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: sourceColumn.implicitHeight + 26
                    radius: 16
                    color: "#fffaf2"
                    border.width: 1
                    border.color: "#ded5c6"

                    ColumnLayout {
                        id: sourceColumn
                        anchors.fill: parent
                        anchors.margins: 13
                        spacing: 6
                        Label {
                            text: qsTr("Source")
                            color: "#9a4d31"
                            font.pixelSize: 12
                            font.weight: Font.DemiBold
                        }
                        Label {
                            Layout.fillWidth: true
                            text: root.importer.fileLabel.length > 0
                                  ? root.importer.fileLabel
                                  : qsTr("No JSON, JSONL, or ZIP bundle selected")
                            color: "#20362e"
                            elide: Text.ElideMiddle
                            wrapMode: root.compact ? Text.WrapAnywhere : Text.NoWrap
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: root.importer.hasPreview
                            text: root.importer.summary
                            color: "#607068"
                            font.pixelSize: 12
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: progressRow.implicitHeight + 28
                    visible: root.importer.busy
                    radius: 16
                    color: "#e3eee2"
                    border.width: 1
                    border.color: "#9ab69d"

                    RowLayout {
                        id: progressRow
                        anchors.fill: parent
                        anchors.margins: 14
                        BusyIndicator {
                            running: parent.parent.visible
                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 28
                        }
                        Label {
                            Layout.fillWidth: true
                            text: root.importer.progressMessage
                            color: "#294c3d"
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: errorColumn.implicitHeight + 28
                    visible: root.importer.errorMessage.length > 0
                    radius: 16
                    color: "#f8e4dc"
                    border.width: 1
                    border.color: "#d58a70"
                    ColumnLayout {
                        id: errorColumn
                        anchors.fill: parent
                        anchors.margins: 14
                        Label {
                            text: qsTr("Import needs attention")
                            color: "#79351f"
                            font.weight: Font.DemiBold
                        }
                        Label {
                            Layout.fillWidth: true
                            text: root.importer.errorMessage
                            color: "#79351f"
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: resultColumn.implicitHeight + 28
                    visible: root.importer.resultMessage.length > 0
                    radius: 16
                    color: "#dcebdc"
                    border.width: 1
                    border.color: "#83a989"
                    ColumnLayout {
                        id: resultColumn
                        anchors.fill: parent
                        anchors.margins: 14
                        Label {
                            text: qsTr("Import complete")
                            color: "#245033"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        Label {
                            Layout.fillWidth: true
                            text: root.importer.resultMessage
                            color: "#245033"
                            wrapMode: Text.WordWrap
                        }
                    }
                }

                Label {
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    visible: root.importer.hasPreview
                    text: qsTr("Recipes in this import")
                    color: "#20362e"
                    font.family: Theme.displayFontFamily
                    font.pixelSize: 21
                    font.weight: Font.DemiBold
                }

                ListView {
                    id: recipeList
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: Math.min(contentHeight, root.compact ? 280 : 330)
                    visible: root.importer.hasPreview
                    model: root.importer.recipes
                    spacing: 7
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    delegate: Rectangle {
                        id: recipeRow
                        required property int index
                        required property var modelData
                        width: recipeList.width
                        height: 58
                        radius: 12
                        color: recipeRow.index % 2 === 0 ? "#fffaf2" : "#eee8dc"
                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 14
                            anchors.rightMargin: 14
                            Label {
                                Layout.fillWidth: true
                                text: recipeRow.modelData.name
                                color: "#20362e"
                                elide: Text.ElideRight
                                font.weight: Font.DemiBold
                            }
                            Label {
                                text: qsTr("%1 ing.  %2 steps  %3 media")
                                      .arg(recipeRow.modelData.ingredients)
                                      .arg(recipeRow.modelData.steps)
                                      .arg(recipeRow.modelData.media)
                                color: "#67736c"
                                font.pixelSize: 11
                            }
                        }
                    }
                    ScrollBar.vertical: ScrollBar {}
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    visible: root.importer.hasPreview
                             && root.importer.conflicts.length > 0
                    spacing: 9
                    Label {
                        text: qsTr("Name conflicts")
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: 21
                        font.weight: Font.DemiBold
                    }
                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Choose what the server should do for every existing name.")
                        color: "#67736c"
                        wrapMode: Text.WordWrap
                    }
                    Repeater {
                        model: root.importer.conflicts
                        delegate: Rectangle {
                            id: conflictRow
                            required property var modelData
                            Layout.fillWidth: true
                            Layout.preferredHeight: conflictLayout.implicitHeight + 24
                            radius: 14
                            color: "#fff6e8"
                            border.width: 1
                            border.color: "#dfbf8d"
                            GridLayout {
                                id: conflictLayout
                                anchors.fill: parent
                                anchors.margins: 12
                                columns: root.compact ? 1 : 3
                                columnSpacing: 10
                                rowSpacing: 8
                                ColumnLayout {
                                    Layout.fillWidth: true
                                    Label {
                                        Layout.fillWidth: true
                                        text: conflictRow.modelData.incomingName
                                        color: "#513a22"
                                        font.weight: Font.DemiBold
                                        elide: Text.ElideRight
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        text: qsTr("Matches: %1")
                                              .arg(conflictRow.modelData.existingName)
                                        color: "#7b654d"
                                        elide: Text.ElideRight
                                        font.pixelSize: 11
                                    }
                                }
                                ComboBox {
                                    id: actionBox
                                    Layout.fillWidth: root.compact
                                    model: [qsTr("Update"), qsTr("Skip"), qsTr("Rename")]
                                    currentIndex: conflictRow.modelData.action === "skip" ? 1
                                                  : conflictRow.modelData.action === "rename" ? 2 : 0
                                    onActivated: root.importer.setConflictAction(
                                                     conflictRow.modelData.conflictId,
                                                     ["update", "skip", "rename"][currentIndex])
                                }
                                TextField {
                                    Layout.fillWidth: true
                                    visible: conflictRow.modelData.showRename
                                    text: conflictRow.modelData.renameTo
                                    placeholderText: qsTr("Unique recipe name")
                                    selectByMouse: true
                                    onEditingFinished: root.importer.setConflictRename(
                                                           conflictRow.modelData.conflictId,
                                                           text)
                                }
                            }
                        }
                    }
                }

                GridLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    visible: root.importer.hasPreview
                    columns: root.compact ? 1 : 2
                    columnSpacing: 14
                    rowSpacing: 14

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: creationColumn.implicitHeight + 28
                        radius: 16
                        color: "#fffaf2"
                        border.width: 1
                        border.color: "#ded5c6"
                        ColumnLayout {
                            id: creationColumn
                            anchors.fill: parent
                            anchors.margins: 14
                            Label {
                                text: qsTr("New library records")
                                color: "#20362e"
                                font.pixelSize: 17
                                font.weight: Font.DemiBold
                            }
                            Repeater {
                                model: root.importer.creations
                                delegate: Label {
                                    id: creationRow
                                    required property var modelData
                                    Layout.fillWidth: true
                                    visible: modelData.items.length > 0
                                    text: qsTr("%1: %2")
                                          .arg(modelData.label)
                                          .arg(modelData.items.join(", "))
                                    color: "#5d6963"
                                    wrapMode: Text.WordWrap
                                    font.pixelSize: 12
                                }
                            }
                        }
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: policyColumn.implicitHeight + 28
                        radius: 16
                        color: "#e8eee8"
                        border.width: 1
                        border.color: "#b6c6b8"
                        ColumnLayout {
                            id: policyColumn
                            anchors.fill: parent
                            anchors.margins: 14
                            Label {
                                text: qsTr("Existing recipe media")
                                color: "#20362e"
                                font.pixelSize: 17
                                font.weight: Font.DemiBold
                            }
                            ComboBox {
                                id: mediaPolicyBox
                                Layout.fillWidth: true
                                model: [qsTr("Skip existing media"),
                                        qsTr("Append media"),
                                        qsTr("Replace media")]
                                currentIndex: root.importer.mediaPolicy === "skip" ? 0
                                              : root.importer.mediaPolicy === "replace" ? 2 : 1
                                enabled: root.importer.state === "preview"
                                onActivated: root.importer.setMediaPolicy(
                                                 ["skip", "append", "replace"][currentIndex])
                            }
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("New recipes always receive their available images.")
                                color: "#617068"
                                wrapMode: Text.WordWrap
                                font.pixelSize: 11
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    Layout.preferredHeight: warningColumn.implicitHeight + 28
                    visible: root.importer.hasPreview
                             && root.importer.warnings.length > 0
                    radius: 16
                    color: "#f7edcf"
                    border.width: 1
                    border.color: "#d9be73"
                    ColumnLayout {
                        id: warningColumn
                        anchors.fill: parent
                        anchors.margins: 14
                        Label {
                            text: qsTr("Warnings")
                            color: "#674f18"
                            font.weight: Font.DemiBold
                        }
                        Repeater {
                            model: root.importer.warnings
                            delegate: Label {
                                required property string modelData
                                Layout.fillWidth: true
                                text: "- " + modelData
                                color: "#674f18"
                                wrapMode: Text.WordWrap
                                font.pixelSize: 12
                            }
                        }
                    }
                }

                RowLayout {
                    Layout.fillWidth: true
                    Layout.leftMargin: root.inset
                    Layout.rightMargin: root.inset
                    visible: root.importer.hasPreview
                    spacing: 10
                    Item { Layout.fillWidth: true }
                    Button {
                        text: qsTr("Clear")
                        enabled: !root.importer.busy
                        onClicked: root.importer.clear()
                    }
                    Button {
                        id: executeButton
                        text: qsTr("Import to server")
                        enabled: root.importer.canImport
                        onClicked: root.importer.execute()
                        contentItem: Label {
                            text: executeButton.text
                            color: "#fffaf2"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                            font.weight: Font.DemiBold
                        }
                        background: Rectangle {
                            radius: 12
                            color: executeButton.enabled ? "#d2653f" : "#b8ada3"
                        }
                    }
                }

                Item { Layout.preferredHeight: 18 }
            }
        }
    }
}
