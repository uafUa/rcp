// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    required property var backend
    required property bool compact
    readonly property var library: backend.referenceLibrary
    readonly property int inset: compact ? 14 : 24
    signal sectionRequested(string section)

    Connections {
        target: root.library
        function onChanged() {
            if (librarySearch.sectionWhenEdited !== root.library.section) {
                librarySearch.text = ""
                librarySearch.sectionWhenEdited = root.library.section
            }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        spacing: 0

        Item {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 74 : 92

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: root.inset
                anchors.rightMargin: root.inset
                spacing: 12

                ColumnLayout {
                    Layout.fillWidth: true
                    spacing: 2
                    Label {
                        Layout.fillWidth: true
                        text: root.library.title
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: root.compact ? 25 : 32
                        font.weight: Font.DemiBold
                        elide: Text.ElideRight
                    }
                    Label {
                        visible: !root.compact
                        text: qsTr("%1 of %2 entries")
                                  .arg(root.library.visibleCount)
                                  .arg(root.library.sourceCount)
                        color: "#67736c"
                        font.pixelSize: 12
                    }
                }

                StatusPill { connectionStatus: root.backend.connectionState }

                RoundButton {
                    visible: root.compact
                    text: "..."
                    Accessible.name: qsTr("Open navigation")
                    onClicked: referenceNavigation.popup()
                    background: Rectangle {
                        radius: width / 2
                        color: "#e8e0d2"
                    }

                    Menu {
                        id: referenceNavigation
                        MenuItem {
                            text: qsTr("Recipes")
                            onTriggered: root.sectionRequested("recipes")
                        }
                        MenuItem {
                            text: qsTr("Shopping")
                            onTriggered: root.sectionRequested("shopping")
                        }
                        MenuItem {
                            text: qsTr("Ingredients")
                            onTriggered: root.sectionRequested("ingredients")
                        }
                        MenuItem {
                            text: qsTr("Baking forms")
                            onTriggered: root.sectionRequested("forms")
                        }
                        MenuItem {
                            text: qsTr("Measurement units")
                            onTriggered: root.sectionRequested("units")
                        }
                        MenuItem {
                            text: qsTr("Taxonomies")
                            onTriggered: root.sectionRequested("taxonomy")
                        }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: root.inset
            Layout.rightMargin: root.inset
            Layout.preferredHeight: root.compact
                                    ? (root.library.section === "units" ? 164 : 108)
                                    : 76
            radius: 16
            color: "#fffaf2"
            border.width: 1
            border.color: "#ded5c6"

            GridLayout {
                anchors.fill: parent
                anchors.margins: 12
                columns: root.compact ? 2 : 4
                columnSpacing: 10
                rowSpacing: 10

                TextField {
                    id: librarySearch
                    property string sectionWhenEdited: root.library.section
                    Layout.fillWidth: true
                    Layout.columnSpan: root.compact ? 2 : 1
                    Layout.preferredHeight: 46
                    placeholderText: root.library.queryPlaceholder
                    selectByMouse: true
                    onTextEdited: {
                        sectionWhenEdited = root.library.section
                        root.library.setQuery(text)
                    }
                    background: Rectangle {
                        radius: 12
                        color: "#f4efe5"
                        border.width: librarySearch.activeFocus ? 2 : 1
                        border.color: librarySearch.activeFocus
                                      ? "#d36d43" : "#d3c9b9"
                    }
                }

                Button {
                    id: primaryFilterButton
                    Layout.fillWidth: true
                    Layout.preferredHeight: 46
                    text: root.library.primaryFilterSummary
                    Accessible.name: qsTr("Filter: %1").arg(text)
                    onClicked: primaryFilterMenu.popup()

                    Menu {
                        id: primaryFilterMenu
                        width: Math.max(primaryFilterButton.width, 220)

                        Repeater {
                            model: root.library.primaryFilterOptions
                            delegate: MenuItem {
                                id: primaryFilterItem
                                required property string modelData
                                text: modelData
                                checkable: true
                                checked: root.library.isPrimaryFilterSelected(modelData)
                                onTriggered: root.library.selectPrimaryFilter(modelData)
                            }
                        }
                    }
                }

                Button {
                    id: secondaryFilterButton
                    visible: root.library.section === "units"
                    Layout.fillWidth: true
                    Layout.preferredHeight: visible ? 46 : 0
                    text: root.library.secondaryFilterSummary
                    Accessible.name: qsTr("System filter: %1").arg(text)
                    onClicked: secondaryFilterMenu.popup()

                    Menu {
                        id: secondaryFilterMenu
                        width: Math.max(secondaryFilterButton.width, 180)
                        Repeater {
                            model: root.library.secondaryFilterOptions
                            delegate: MenuItem {
                                id: secondaryFilterItem
                                required property string modelData
                                text: modelData
                                checkable: true
                                checked: text === root.library.secondaryFilterSummary
                                onTriggered: root.library.selectSecondaryFilter(modelData)
                            }
                        }
                    }
                }

                Button {
                    visible: !root.compact
                    Layout.preferredHeight: 46
                    text: qsTr("Reload")
                    onClicked: root.library.reload()
                    background: Rectangle {
                        radius: 12
                        color: "#e8e0d2"
                    }
                }
            }
        }

        Item { Layout.preferredHeight: 12 }

        GridView {
            id: libraryGrid
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: root.inset - 7
            Layout.rightMargin: root.inset - 7
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            model: root.library.items
            readonly property int columns: width >= 1000 ? 3 : width >= 620 ? 2 : 1
            cellWidth: width / columns
            cellHeight: root.compact ? 232 : 250

            delegate: Item {
                id: itemDelegate
                required property var modelData
                width: libraryGrid.cellWidth
                height: libraryGrid.cellHeight

                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 7
                    radius: 18
                    color: "#fffcf7"
                    border.width: 1
                    border.color: itemDelegate.modelData.emphasized
                                  ? "#9ab69d" : "#ddd3c3"

                    ColumnLayout {
                        anchors.fill: parent
                        anchors.margins: 16
                        spacing: 8

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 10
                            Rectangle {
                                Layout.preferredWidth: 42
                                Layout.preferredHeight: 42
                                radius: 12
                                color: root.library.section === "forms"
                                       ? "#f3dfc1" : "#e3ece0"
                                Label {
                                    anchors.centerIn: parent
                                    text: root.library.section === "forms" ? "F"
                                          : root.library.section === "units" ? "U" : "I"
                                    color: "#315143"
                                    font.family: Theme.displayFontFamily
                                    font.pixelSize: 19
                                    font.weight: Font.Bold
                                }
                            }
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 2
                                Label {
                                    Layout.fillWidth: true
                                    text: itemDelegate.modelData.title
                                    color: "#20362e"
                                    font.family: Theme.displayFontFamily
                                    font.pixelSize: 20
                                    font.weight: Font.DemiBold
                                    elide: Text.ElideRight
                                }
                                Label {
                                    Layout.fillWidth: true
                                    text: itemDelegate.modelData.subtitle
                                    color: "#8b593f"
                                    font.pixelSize: 12
                                    elide: Text.ElideRight
                                }
                            }
                        }

                        Rectangle {
                            visible: itemDelegate.modelData.badge.length > 0
                            Layout.preferredWidth: badgeLabel.implicitWidth + 20
                            Layout.preferredHeight: visible ? 28 : 0
                            radius: 14
                            color: "#e7eee3"
                            Label {
                                id: badgeLabel
                                anchors.centerIn: parent
                                text: itemDelegate.modelData.badge
                                color: "#315143"
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: itemDelegate.modelData.detailPrimary
                            color: "#40584d"
                            font.pixelSize: 13
                            wrapMode: Text.WordWrap
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: itemDelegate.modelData.detailSecondary
                            color: "#6d776f"
                            font.pixelSize: 12
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: itemDelegate.modelData.description
                            color: "#6d776f"
                            font.pixelSize: 11
                            wrapMode: Text.WordWrap
                            maximumLineCount: 2
                            elide: Text.ElideRight
                        }
                        Item { Layout.fillHeight: true }
                        Label {
                            Layout.fillWidth: true
                            visible: text.length > 0
                            text: itemDelegate.modelData.footer
                            color: itemDelegate.modelData.emphasized
                                   ? "#3d674f" : "#9b5033"
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                            elide: Text.ElideRight
                        }
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {}
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.preferredHeight: root.compact ? 48 : 0
            visible: root.compact
            color: "#1f4538"
            Label {
                anchors.centerIn: parent
                text: qsTr("%1 of %2 entries")
                          .arg(root.library.visibleCount)
                          .arg(root.library.sourceCount)
                color: "#e4eee8"
                font.pixelSize: 12
            }
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: root.library.loading
        visible: running
    }

    Column {
        anchors.centerIn: parent
        spacing: 10
        visible: !root.library.loading
                 && (root.library.hasError || root.library.visibleCount === 0)
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.library.hasError
                  ? qsTr("Could not load %1").arg(root.library.title.toLowerCase())
                  : qsTr("No matching entries")
            color: "#294238"
            font.family: Theme.displayFontFamily
            font.pixelSize: 23
        }
        Label {
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.min(implicitWidth, 460)
            visible: root.library.hasError
            text: root.library.errorMessage
            color: "#9b5033"
            horizontalAlignment: Text.AlignHCenter
            wrapMode: Text.WordWrap
        }
        Button {
            anchors.horizontalCenter: parent.horizontalCenter
            visible: root.library.hasError
            text: qsTr("Try again")
            onClicked: root.library.reload()
        }
    }
}
