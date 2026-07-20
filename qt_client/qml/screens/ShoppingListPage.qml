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
    readonly property var shopping: backend.shoppingList
    readonly property int inset: compact ? 14 : 24
    signal sectionRequested(string section)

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
                        text: qsTr("Shopping workspace")
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: root.compact ? 25 : 32
                        font.weight: Font.DemiBold
                    }
                    Label {
                        visible: !root.compact
                        text: qsTr("Combine recipes through the home-core server")
                        color: "#67736c"
                        font.pixelSize: 12
                    }
                }

                StatusPill { connectionStatus: root.backend.connectionState }

                RoundButton {
                    visible: root.compact
                    text: "..."
                    Accessible.name: qsTr("Open navigation")
                    onClicked: shoppingNavigation.popup()
                    background: Rectangle { radius: width / 2; color: "#e8e0d2" }

                    Menu {
                        id: shoppingNavigation
                        MenuItem { text: qsTr("Recipes"); onTriggered: root.sectionRequested("recipes") }
                        MenuItem { text: qsTr("Ingredients"); onTriggered: root.sectionRequested("ingredients") }
                        MenuItem { text: qsTr("Baking forms"); onTriggered: root.sectionRequested("forms") }
                        MenuItem { text: qsTr("Measurement units"); onTriggered: root.sectionRequested("units") }
                        MenuItem { text: qsTr("Taxonomies"); onTriggered: root.sectionRequested("taxonomy") }
                    }
                }
            }
        }

        Flickable {
            id: workspace
            Layout.fillWidth: true
            Layout.fillHeight: true
            contentWidth: width
            contentHeight: workspaceGrid.implicitHeight + root.inset * 2
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            GridLayout {
                id: workspaceGrid
                x: root.inset
                y: 4
                width: workspace.width - root.inset * 2
                columns: root.compact ? 1 : 2
                columnSpacing: 16
                rowSpacing: 16

                Rectangle {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    implicitHeight: selectorColumn.implicitHeight + 32
                    radius: 18
                    color: "#fffaf2"
                    border.width: 1
                    border.color: "#d8cebe"

                    ColumnLayout {
                        id: selectorColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12

                        Label {
                            text: qsTr("Select recipes")
                            color: "#20362e"
                            font.family: Theme.displayFontFamily
                            font.pixelSize: 23
                            font.weight: Font.DemiBold
                        }
                        Label {
                            Layout.fillWidth: true
                            text: qsTr("Quantities represent complete recipe batches.")
                            color: "#69756e"
                            wrapMode: Text.WordWrap
                            font.pixelSize: 12
                        }
                        TextField {
                            Layout.fillWidth: true
                            placeholderText: qsTr("Shopping-list name")
                            text: root.shopping.listName
                            selectByMouse: true
                            onEditingFinished: root.shopping.listName = text
                            background: Rectangle {
                                radius: 12
                                color: "#f4efe5"
                                border.width: parent.activeFocus ? 2 : 1
                                border.color: parent.activeFocus ? "#d36d43" : "#d3c9b9"
                            }
                        }

                        Repeater {
                            model: root.shopping.recipeItems
                            delegate: Rectangle {
                                id: recipeChoice
                                required property var modelData
                                Layout.fillWidth: true
                                implicitHeight: 72
                                radius: 13
                                color: modelData.selected ? "#e5eee3" : "#fffcf7"
                                border.width: 1
                                border.color: modelData.selected ? "#8eaf96" : "#ded5c7"

                                RowLayout {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 10
                                    spacing: 8

                                    CheckBox {
                                        checked: recipeChoice.modelData.selected
                                        Accessible.name: qsTr("Select %1").arg(recipeChoice.modelData.name)
                                        onToggled: root.shopping.toggleRecipe(
                                                       Number(recipeChoice.modelData.recipeId))
                                    }
                                    ColumnLayout {
                                        Layout.fillWidth: true
                                        spacing: 2
                                        Label {
                                            Layout.fillWidth: true
                                            text: recipeChoice.modelData.name
                                            color: "#243f34"
                                            font.weight: Font.DemiBold
                                            elide: Text.ElideRight
                                        }
                                        Label {
                                            Layout.fillWidth: true
                                            text: recipeChoice.modelData.meta
                                            color: "#758078"
                                            font.pixelSize: 11
                                            elide: Text.ElideRight
                                        }
                                    }
                                    RowLayout {
                                        visible: recipeChoice.modelData.selected
                                        spacing: 4
                                        Button {
                                            text: "-"
                                            implicitWidth: 38
                                            Accessible.name: qsTr("Decrease %1 quantity").arg(recipeChoice.modelData.name)
                                            onClicked: root.shopping.setRecipeQuantity(
                                                           Number(recipeChoice.modelData.recipeId),
                                                           recipeChoice.modelData.quantity - 1)
                                        }
                                        Label {
                                            text: recipeChoice.modelData.quantity
                                            color: "#20362e"
                                            font.weight: Font.Bold
                                            horizontalAlignment: Text.AlignHCenter
                                            Layout.preferredWidth: 24
                                        }
                                        Button {
                                            text: "+"
                                            implicitWidth: 38
                                            Accessible.name: qsTr("Increase %1 quantity").arg(recipeChoice.modelData.name)
                                            onClicked: root.shopping.setRecipeQuantity(
                                                           Number(recipeChoice.modelData.recipeId),
                                                           recipeChoice.modelData.quantity + 1)
                                        }
                                    }
                                }
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: root.shopping.hasError
                            text: root.shopping.errorMessage
                            color: "#9b5033"
                            wrapMode: Text.WordWrap
                        }
                        Button {
                            id: generateButton
                            Layout.fillWidth: true
                            Layout.preferredHeight: 48
                            text: root.shopping.loading
                                  ? qsTr("Generating...")
                                  : qsTr("Generate shopping list (%1)")
                                      .arg(root.shopping.selectedRecipeCount)
                            enabled: !root.shopping.loading
                                     && root.shopping.selectedRecipeCount > 0
                            onClicked: root.shopping.generate()
                            contentItem: Label {
                                text: generateButton.text
                                color: "#fff8e9"
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                font.weight: Font.DemiBold
                            }
                            background: Rectangle {
                                radius: 12
                                color: parent.enabled ? "#1f5a48" : "#86958e"
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.alignment: Qt.AlignTop
                    implicitHeight: resultColumn.implicitHeight + 32
                    radius: 18
                    color: "#fffcf7"
                    border.width: 1
                    border.color: "#d8cebe"

                    ColumnLayout {
                        id: resultColumn
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 16
                        spacing: 12

                        RowLayout {
                            Layout.fillWidth: true
                            Label {
                                Layout.fillWidth: true
                                text: qsTr("Shopping list")
                                color: "#20362e"
                                font.family: Theme.displayFontFamily
                                font.pixelSize: 23
                                font.weight: Font.DemiBold
                            }
                            Label {
                                visible: root.shopping.hasResults
                                text: qsTr("%1 / %2 checked")
                                          .arg(root.shopping.checkedCount)
                                          .arg(root.shopping.ingredientCount)
                                color: "#587568"
                                font.pixelSize: 11
                            }
                        }

                        Rectangle {
                            Layout.fillWidth: true
                            implicitHeight: 64
                            visible: root.shopping.hasResults
                            radius: 12
                            color: "#e7eee3"
                            RowLayout {
                                anchors.fill: parent
                                anchors.leftMargin: 14
                                anchors.rightMargin: 14
                                Label {
                                    Layout.fillWidth: true
                                    text: qsTr("%1 items").arg(root.shopping.ingredientCount)
                                    color: "#315143"
                                    font.weight: Font.Bold
                                }
                                Label {
                                    text: qsTr("%1 categories").arg(root.shopping.categoryCount)
                                    color: "#8a573f"
                                    font.weight: Font.DemiBold
                                }
                            }
                        }

                        RowLayout {
                            visible: root.shopping.hasResults
                            Layout.fillWidth: true
                            Button { text: qsTr("Check all"); onClicked: root.shopping.checkAll() }
                            Button { text: qsTr("Uncheck all"); onClicked: root.shopping.uncheckAll() }
                            Item { Layout.fillWidth: true }
                            Button { text: qsTr("Clear"); onClicked: root.shopping.clear() }
                        }

                        ColumnLayout {
                            Layout.fillWidth: true
                            visible: !root.shopping.hasResults && !root.shopping.loading
                            spacing: 8
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("No shopping list generated")
                                color: "#50675c"
                                font.pixelSize: 18
                                font.weight: Font.DemiBold
                            }
                            Label {
                                Layout.alignment: Qt.AlignHCenter
                                text: qsTr("Select recipes, adjust batches, and generate.")
                                color: "#7a847e"
                                horizontalAlignment: Text.AlignHCenter
                                wrapMode: Text.WordWrap
                            }
                        }

                        Repeater {
                            model: root.shopping.ingredientItems
                            delegate: ColumnLayout {
                                id: ingredientRow
                                required property var modelData
                                Layout.fillWidth: true
                                spacing: 5

                                RowLayout {
                                    visible: ingredientRow.modelData.showCategory
                                    Layout.fillWidth: true
                                    Layout.topMargin: 8
                                    Label {
                                        Layout.fillWidth: true
                                        text: ingredientRow.modelData.category
                                        color: "#8b593f"
                                        font.family: Theme.displayFontFamily
                                        font.pixelSize: 19
                                        font.weight: Font.DemiBold
                                    }
                                    Rectangle {
                                        implicitWidth: categoryCount.implicitWidth + 16
                                        implicitHeight: 25
                                        radius: 12
                                        color: "#f1d6ac"
                                        Label {
                                            id: categoryCount
                                            anchors.centerIn: parent
                                            text: ingredientRow.modelData.categoryCount
                                            color: "#6f452f"
                                            font.pixelSize: 11
                                            font.weight: Font.Bold
                                        }
                                    }
                                }

                                Rectangle {
                                    Layout.fillWidth: true
                                    implicitHeight: ingredientContent.implicitHeight + 18
                                    radius: 11
                                    color: ingredientRow.modelData.checked ? "#e4ece2" : "#f8f3e9"

                                    RowLayout {
                                        id: ingredientContent
                                        anchors.left: parent.left
                                        anchors.right: parent.right
                                        anchors.verticalCenter: parent.verticalCenter
                                        anchors.leftMargin: 8
                                        anchors.rightMargin: 10
                                        spacing: 7
                                        CheckBox {
                                            checked: ingredientRow.modelData.checked
                                            Accessible.name: qsTr("Check %1").arg(ingredientRow.modelData.name)
                                            onToggled: root.shopping.toggleIngredientChecked(
                                                           ingredientRow.modelData.itemIndex)
                                        }
                                        ColumnLayout {
                                            Layout.fillWidth: true
                                            spacing: 2
                                            Label {
                                                Layout.fillWidth: true
                                                text: "%1 %2  %3"
                                                    .arg(ingredientRow.modelData.quantity)
                                                    .arg(ingredientRow.modelData.unit)
                                                    .arg(ingredientRow.modelData.name)
                                                color: "#263f35"
                                                font.weight: Font.DemiBold
                                                font.strikeout: ingredientRow.modelData.checked
                                                wrapMode: Text.WordWrap
                                            }
                                            Label {
                                                Layout.fillWidth: true
                                                visible: text.length > 0
                                                text: qsTr("From: %1").arg(ingredientRow.modelData.sources)
                                                color: "#718078"
                                                font.pixelSize: 11
                                                wrapMode: Text.WordWrap
                                            }
                                        }
                                    }
                                }
                            }
                        }

                        BusyIndicator {
                            Layout.alignment: Qt.AlignHCenter
                            running: root.shopping.loading
                            visible: running
                        }
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {}
        }
    }
}
