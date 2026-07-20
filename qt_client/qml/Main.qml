// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Dialogs as Dialogs
import QtQuick.Layouts
import "components"
import "screens"

ApplicationWindow {
    id: root

    readonly property var backend: App
    readonly property bool compact: width < 760
    readonly property int horizontalInset: compact ? 14 : 24
    property string currentSection: "recipes"

    function navigate(section) {
        currentSection = section
        if (section === "ingredients" || section === "forms" || section === "units")
            backend.referenceLibrary.showSection(section)
        else if (section === "taxonomy")
            backend.taxonomy.showType(backend.taxonomy.type)
    }

    width: 1120
    height: 760
    minimumWidth: 360
    minimumHeight: 540
    visible: true
    title: qsTr("Recipe Room")
    color: "#f4f0e7"

    Component.onCompleted: root.backend.start()

    Rectangle {
        anchors.fill: parent
        color: "#f4f0e7"

        Rectangle {
            width: 420
            height: 420
            radius: 210
            x: parent.width - width * 0.58
            y: -height * 0.55
            color: "#e4dbc8"
            opacity: 0.58
        }

        Rectangle {
            width: 260
            height: 260
            radius: 130
            x: -width * 0.5
            y: parent.height - height * 0.62
            color: "#d9e4d6"
            opacity: 0.64
        }
    }

    Item {
        id: safeContent
        anchors.fill: parent
        anchors.topMargin: root.SafeArea.margins.top
        anchors.leftMargin: root.SafeArea.margins.left
        anchors.rightMargin: root.SafeArea.margins.right
        anchors.bottomMargin: root.SafeArea.margins.bottom

        RowLayout {
            anchors.fill: parent
            spacing: 0

            Rectangle {
                Layout.fillHeight: true
                Layout.preferredWidth: root.compact ? 0 : 244
                visible: !root.compact
                color: "#1f4538"

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 22
                    spacing: 18

                    Label {
                        text: qsTr("Recipe\nRoom")
                        color: "#fff8e9"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: 34
                        font.weight: Font.DemiBold
                        lineHeight: 0.88
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("Qt 6.11 native client")
                        color: "#bdd0c5"
                        wrapMode: Text.WordWrap
                        font.pixelSize: 13
                    }

                    Rectangle {
                        Layout.fillWidth: true
                        Layout.preferredHeight: 1
                        color: "#496b5e"
                    }

                    Repeater {
                        model: [
                            { "label": qsTr("Recipes"), "section": "recipes" },
                            { "label": qsTr("Shopping"), "section": "shopping" },
                            { "label": qsTr("Ingredients"), "section": "ingredients" },
                            { "label": qsTr("Baking forms"), "section": "forms" },
                            { "label": qsTr("Measurement units"), "section": "units" },
                            { "label": qsTr("Taxonomies"), "section": "taxonomy" },
                            { "label": qsTr("Import"), "section": "import" }
                        ]

                        delegate: Button {
                            id: navigationButton
                            required property var modelData
                            Layout.fillWidth: true
                            text: modelData.label
                            onClicked: root.navigate(modelData.section)
                            contentItem: Label {
                                text: navigationButton.text
                                color: root.currentSection === navigationButton.modelData.section
                                       ? "#20362e" : "#e4eee8"
                                horizontalAlignment: Text.AlignLeft
                                verticalAlignment: Text.AlignVCenter
                                leftPadding: 12
                                font.weight: Font.DemiBold
                            }
                            background: Rectangle {
                                radius: 12
                                color: root.currentSection === navigationButton.modelData.section
                                       ? "#f1d6ac" : "transparent"
                                border.width: root.currentSection === navigationButton.modelData.section
                                              ? 0 : 1
                                border.color: "#496b5e"
                            }
                        }
                    }

                    Button {
                        id: connectionButton
                        Layout.fillWidth: true
                        text: qsTr("Connection settings")
                        onClicked: connectionDialog.open()
                        contentItem: Label {
                            text: connectionButton.text
                            color: "#fff8e9"
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                        background: Rectangle {
                            radius: 12
                            color: "#345f50"
                            border.width: 1
                            border.color: "#6f9184"
                        }
                    }

                    Item { Layout.fillHeight: true }

                    CheckBox {
                        id: desktopStress
                        text: qsTr("420-row stress mode")
                        onToggled: root.backend.setStressMode(checked)
                        contentItem: Label {
                            leftPadding: desktopStress.indicator.width + 9
                            text: desktopStress.text
                            color: "#dce8e1"
                            verticalAlignment: Text.AlignVCenter
                            font.pixelSize: 12
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        text: qsTr("%1 source / %2 visible")
                                  .arg(root.backend.recipeModel.sourceCount)
                                  .arg(root.backend.recipeModel.visibleCount)
                        color: "#a9c1b6"
                        font.pixelSize: 12
                    }
                }
            }

            ColumnLayout {
                id: recipeLibraryPage
                Layout.fillWidth: true
                Layout.fillHeight: true
                visible: root.currentSection === "recipes"
                spacing: 0

                Item {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.compact ? 74 : 92

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: root.horizontalInset
                        anchors.rightMargin: root.horizontalInset
                        spacing: 12

                        ColumnLayout {
                            Layout.fillWidth: true
                            spacing: 2

                            Label {
                                text: root.compact ? qsTr("Recipe Room") : qsTr("The recipe library")
                                color: "#20362e"
                                font.family: Theme.displayFontFamily
                                font.pixelSize: root.compact ? 25 : 32
                                font.weight: Font.DemiBold
                            }
                            Label {
                                Layout.fillWidth: true
                                visible: !root.compact
                                text: root.backend.statusMessage
                                color: "#67736c"
                                elide: Text.ElideRight
                                font.pixelSize: 12
                            }
                        }

                        StatusPill { connectionStatus: root.backend.connectionState }

                        RoundButton {
                            text: "..."
                            visible: root.compact
                            onClicked: compactMenu.open()
                            background: Rectangle {
                                radius: width / 2
                                color: "#e8e0d2"
                            }

                            Menu {
                                id: compactMenu
                                y: parent.height
                                MenuItem {
                                    text: qsTr("Shopping")
                                    onTriggered: root.navigate("shopping")
                                }
                                MenuItem {
                                    text: qsTr("Ingredients")
                                    onTriggered: root.navigate("ingredients")
                                }
                                MenuItem {
                                    text: qsTr("Baking forms")
                                    onTriggered: root.navigate("forms")
                                }
                                MenuItem {
                                    text: qsTr("Measurement units")
                                    onTriggered: root.navigate("units")
                                }
                                MenuItem {
                                    text: qsTr("Taxonomies")
                                    onTriggered: root.navigate("taxonomy")
                                }
                                MenuSeparator {}
                                MenuItem {
                                    text: qsTr("Connection settings")
                                    onTriggered: connectionDialog.open()
                                }
                                MenuItem {
                                    text: qsTr("Import recipes")
                                    onTriggered: root.navigate("import")
                                }
                                MenuSeparator {}
                                MenuItem {
                                    text: qsTr("Reload")
                                    onTriggered: root.backend.reload()
                                }
                            }
                        }
                    }
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.compact ? 150 : 76
                    Layout.leftMargin: root.horizontalInset
                    Layout.rightMargin: root.horizontalInset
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
                            id: searchField
                            Layout.fillWidth: true
                            Layout.columnSpan: root.compact ? 2 : 1
                            Layout.preferredHeight: 46
                            placeholderText: qsTr("Search recipes or tags")
                            selectByMouse: true
                            onTextEdited: root.backend.setQuery(text)
                            background: Rectangle {
                                radius: 12
                                color: "#f4efe5"
                                border.width: searchField.activeFocus ? 2 : 1
                                border.color: searchField.activeFocus ? "#d36d43" : "#d3c9b9"
                            }
                        }

                        ComboBox {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            model: root.backend.recipeModel.categories
                            onActivated: root.backend.setCategory(currentText)
                        }

                        ComboBox {
                            Layout.fillWidth: true
                            Layout.preferredHeight: 46
                            model: root.backend.recipeModel.difficulties
                            onActivated: root.backend.setDifficulty(currentText)
                        }

                        Button {
                            visible: !root.compact
                            Layout.preferredHeight: 46
                            text: qsTr("Reload")
                            onClicked: root.backend.reload()
                            background: Rectangle {
                                radius: 12
                                color: "#e8e0d2"
                            }
                        }
                    }
                }

                Item { Layout.preferredHeight: 12 }

                GridView {
                    id: recipeGrid
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.leftMargin: root.horizontalInset - 7
                    Layout.rightMargin: root.horizontalInset - 7
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds
                    model: root.backend.recipeModel

                    readonly property int columns: width >= 1030 ? 3 : width >= 650 ? 2 : 1
                    cellWidth: width / columns
                    cellHeight: root.compact ? 242 : 268

                    delegate: Item {
                        id: delegateRoot
                        required property int index
                        required property var recipeId
                        required property string name
                        required property string category
                        required property string difficulty
                        required property string meta
                        required property string thumbnailSource
                        required property bool hasPhoto

                        width: recipeGrid.cellWidth
                        height: recipeGrid.cellHeight

                        RecipeCard {
                            anchors.fill: parent
                            anchors.margins: 7
                            recipeName: delegateRoot.name
                            category: delegateRoot.category
                            difficulty: delegateRoot.difficulty
                            meta: delegateRoot.meta
                            thumbnailSource: delegateRoot.thumbnailSource
                            hasPhoto: delegateRoot.hasPhoto
                            onActivated: root.backend.openRecipe(
                                             Number(delegateRoot.recipeId))
                        }
                    }

                    ScrollBar.vertical: ScrollBar {}
                }

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredHeight: root.compact ? 52 : 0
                    visible: root.compact
                    color: "#1f4538"

                    RowLayout {
                        anchors.fill: parent
                        anchors.leftMargin: 14
                        anchors.rightMargin: 14

                        Label {
                            Layout.fillWidth: true
                            text: qsTr("%1 recipes visible")
                                      .arg(root.backend.recipeModel.visibleCount)
                            color: "#e4eee8"
                            font.pixelSize: 12
                        }

                        CheckBox {
                            id: compactStress
                            text: qsTr("Stress")
                            onToggled: root.backend.setStressMode(checked)
                            contentItem: Label {
                                leftPadding: compactStress.indicator.width + 8
                                text: compactStress.text
                                color: "#e4eee8"
                                verticalAlignment: Text.AlignVCenter
                            }
                        }
                    }
                }
            }

            ReferenceLibrariesPage {
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: root.backend
                compact: root.compact
                visible: root.currentSection === "ingredients"
                         || root.currentSection === "forms"
                         || root.currentSection === "units"
                onSectionRequested: section => root.navigate(section)
            }

            ShoppingListPage {
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: root.backend
                compact: root.compact
                visible: root.currentSection === "shopping"
                onSectionRequested: section => root.navigate(section)
            }

            TaxonomyPage {
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: root.backend
                compact: root.compact
                visible: root.currentSection === "taxonomy"
                onSectionRequested: section => root.navigate(section)
            }

            ImportPage {
                Layout.fillWidth: true
                Layout.fillHeight: true
                backend: root.backend
                compact: root.compact
                visible: root.currentSection === "import"
                onSectionRequested: section => root.navigate(section)
                onDocumentRequested: documentDialog.open()
            }
        }

        BusyIndicator {
            anchors.centerIn: parent
            running: root.backend.busy && root.backend.recipeModel.sourceCount === 0
            visible: root.currentSection === "recipes" && running
        }

        Column {
            anchors.centerIn: parent
            spacing: 12
            visible: root.currentSection === "recipes"
                     && !root.backend.busy
                     && root.backend.recipeModel.visibleCount === 0

            Label {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.backend.recipeModel.sourceCount === 0
                      ? qsTr("No recipes arrived") : qsTr("No matching recipes")
                color: "#294238"
                font.family: Theme.displayFontFamily
                font.pixelSize: 24
            }
            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Try again")
                visible: root.backend.recipeModel.sourceCount === 0
                onClicked: root.backend.reload()
            }
        }

        RecipeDetailPage {
            anchors.fill: parent
            backend: root.backend
            visible: root.currentSection === "recipes" && root.backend.detailOpen
            z: 10
        }
    }

    ConnectionDialog {
        id: connectionDialog
        endpoint: root.backend.endpoint
        onSaveRequested: endpoint => root.backend.saveEndpoint(endpoint)
    }

    Dialogs.FileDialog {
        id: documentDialog
        title: qsTr("Choose a recipe import bundle")
        fileMode: Dialogs.FileDialog.OpenFile
        nameFilters: [qsTr("Recipe imports (*.zip *.json *.jsonl)"),
                      qsTr("All files (*)")]
        onAccepted: {
            root.navigate("import")
            root.backend.recipeImport.selectDocument(selectedFile)
        }
    }
}
