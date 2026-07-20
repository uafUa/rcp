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
    readonly property var taxonomy: backend.taxonomy
    readonly property int inset: compact ? 14 : 24
    property int createParentId: 0
    property string createParentName: ""
    property int moveNodeId: 0
    property int moveParentId: 0
    property var moveOptions: []
    property int deleteNodeId: 0
    property string deleteNodeName: ""
    property bool deleteHasChildren: false
    signal sectionRequested(string section)

    function openCreate(parentId, parentName) {
        createParentId = parentId
        createParentName = parentName
        createName.text = ""
        createDescription.text = ""
        createDialog.open()
        createName.forceActiveFocus()
    }

    function openMove(node) {
        moveNodeId = Number(node.id)
        moveParentId = Number(node.parentId)
        moveOptions = taxonomy.moveParentOptions(moveNodeId)
        moveDialog.open()
    }

    function openDelete(node) {
        deleteNodeId = Number(node.id)
        deleteNodeName = node.name
        deleteHasChildren = node.hasChildren
        deleteDialog.open()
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
                        text: qsTr("Taxonomy studio")
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: root.compact ? 25 : 32
                        font.weight: Font.DemiBold
                    }
                    Label {
                        visible: !root.compact
                        text: qsTr("Organize categories, ingredient classes, and tags")
                        color: "#67736c"
                        font.pixelSize: 12
                    }
                }

                StatusPill { connectionStatus: root.backend.connectionState }

                RoundButton {
                    visible: root.compact
                    text: "..."
                    Accessible.name: qsTr("Open navigation")
                    onClicked: taxonomyNavigation.popup()
                    background: Rectangle { radius: width / 2; color: "#e8e0d2" }
                    Menu {
                        id: taxonomyNavigation
                        MenuItem { text: qsTr("Recipes"); onTriggered: root.sectionRequested("recipes") }
                        MenuItem { text: qsTr("Shopping"); onTriggered: root.sectionRequested("shopping") }
                        MenuItem { text: qsTr("Ingredients"); onTriggered: root.sectionRequested("ingredients") }
                        MenuItem { text: qsTr("Baking forms"); onTriggered: root.sectionRequested("forms") }
                        MenuItem { text: qsTr("Measurement units"); onTriggered: root.sectionRequested("units") }
                    }
                }
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: root.inset
            Layout.rightMargin: root.inset
            Layout.preferredHeight: root.compact ? 126 : 72
            radius: 16
            color: "#fffaf2"
            border.width: 1
            border.color: "#ded5c6"

            GridLayout {
                anchors.fill: parent
                anchors.margins: 10
                columns: root.compact ? 3 : 5
                columnSpacing: 8
                rowSpacing: 8

                Button {
                    Layout.fillWidth: true
                    text: qsTr("Categories")
                    checkable: true
                    checked: root.taxonomy.type === "categories"
                    onClicked: root.taxonomy.showType("categories")
                }
                Button {
                    Layout.fillWidth: true
                    text: root.compact ? qsTr("Ingredients") : qsTr("Ingredient classes")
                    checkable: true
                    checked: root.taxonomy.type === "ingredient-taxonomies"
                    onClicked: root.taxonomy.showType("ingredient-taxonomies")
                }
                Button {
                    Layout.fillWidth: true
                    text: qsTr("Tags")
                    checkable: true
                    checked: root.taxonomy.type === "tags"
                    onClicked: root.taxonomy.showType("tags")
                }
                Button {
                    id: addTopLevelButton
                    Layout.fillWidth: true
                    Layout.columnSpan: root.compact ? 2 : 1
                    text: qsTr("Add top-level")
                    enabled: !root.taxonomy.busy
                    onClicked: root.openCreate(0, "")
                    background: Rectangle {
                        radius: 10
                        color: parent.enabled ? "#1f5a48" : "#87958f"
                    }
                    contentItem: Label {
                        text: addTopLevelButton.text
                        color: "#fff8e9"
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        font.weight: Font.DemiBold
                    }
                }
                Button {
                    Layout.fillWidth: true
                    text: qsTr("Reload")
                    enabled: !root.taxonomy.busy
                    onClicked: root.taxonomy.reload()
                }
            }
        }

        RowLayout {
            Layout.fillWidth: true
            Layout.leftMargin: root.inset
            Layout.rightMargin: root.inset
            Layout.topMargin: 8
            Layout.bottomMargin: 6
            Label {
                Layout.fillWidth: true
                text: root.taxonomy.statusMessage.length > 0
                      ? root.taxonomy.statusMessage
                      : qsTr("%1 nodes").arg(root.taxonomy.nodeCount)
                color: "#61736a"
                font.pixelSize: 12
                elide: Text.ElideRight
            }
            BusyIndicator {
                running: root.taxonomy.busy
                visible: running
                implicitWidth: 28
                implicitHeight: 28
            }
        }

        Rectangle {
            Layout.fillWidth: true
            Layout.leftMargin: root.inset
            Layout.rightMargin: root.inset
            Layout.preferredHeight: errorLabel.implicitHeight + 20
            visible: root.taxonomy.hasError
            radius: 11
            color: "#f6e4da"
            border.width: 1
            border.color: "#d99b7e"
            Label {
                id: errorLabel
                anchors.fill: parent
                anchors.margins: 10
                text: root.taxonomy.errorMessage
                color: "#8d452c"
                wrapMode: Text.WordWrap
            }
        }

        ListView {
            id: taxonomyList
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.leftMargin: root.inset
            Layout.rightMargin: root.inset
            clip: true
            spacing: 7
            model: root.taxonomy.items
            boundsBehavior: Flickable.StopAtBounds

            delegate: Rectangle {
                id: taxonomyRow
                required property var modelData
                property bool editing: false
                property string originalName: modelData.name
                width: taxonomyList.width
                height: Math.max(66, rowContent.implicitHeight + 18)
                radius: 14
                color: "#fffcf7"
                border.width: 1
                border.color: "#ded5c7"

                RowLayout {
                    id: rowContent
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: 10
                    anchors.rightMargin: 8
                    spacing: 6

                    Item {
                        Layout.preferredWidth: Math.min(taxonomyRow.modelData.depth * 25,
                                                        root.compact ? 75 : 175)
                    }

                    Button {
                        visible: taxonomyRow.modelData.hasChildren
                        Layout.preferredWidth: 38
                        Layout.preferredHeight: 38
                        text: taxonomyRow.modelData.expanded ? "-" : "+"
                        Accessible.name: taxonomyRow.modelData.expanded
                                         ? qsTr("Collapse %1").arg(taxonomyRow.modelData.name)
                                         : qsTr("Expand %1").arg(taxonomyRow.modelData.name)
                        onClicked: root.taxonomy.toggleExpanded(
                                       Number(taxonomyRow.modelData.id))
                    }
                    Item {
                        visible: !taxonomyRow.modelData.hasChildren
                        Layout.preferredWidth: 38
                    }

                    ColumnLayout {
                        Layout.fillWidth: true
                        spacing: 2

                        RowLayout {
                            Layout.fillWidth: true
                            spacing: 6

                            Button {
                                id: nameButton
                                visible: !taxonomyRow.editing
                                Layout.preferredWidth: Math.min(nameLabel.implicitWidth + 18,
                                                                Math.max(120, taxonomyList.width * 0.43))
                                Layout.preferredHeight: 34
                                flat: true
                                Accessible.name: qsTr("Rename %1").arg(taxonomyRow.modelData.name)
                                onClicked: {
                                    taxonomyRow.originalName = taxonomyRow.modelData.name
                                    nameEditor.text = taxonomyRow.modelData.name
                                    taxonomyRow.editing = true
                                    nameEditor.forceActiveFocus()
                                    nameEditor.selectAll()
                                }
                                contentItem: Label {
                                    id: nameLabel
                                    text: taxonomyRow.modelData.name
                                    color: "#243f34"
                                    font.family: Theme.displayFontFamily
                                    font.pixelSize: 18
                                    font.weight: Font.DemiBold
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                }
                                background: Rectangle {
                                    radius: 7
                                    color: nameButton.hovered ? "#f1d6ac" : "transparent"
                                }
                            }

                            TextField {
                                id: nameEditor
                                visible: taxonomyRow.editing
                                Layout.fillWidth: true
                                Layout.preferredHeight: 38
                                onAccepted: {
                                    const proposed = text.trim()
                                    taxonomyRow.editing = false
                                    if (proposed.length > 0
                                            && proposed !== taxonomyRow.originalName) {
                                        root.taxonomy.renameNode(
                                            Number(taxonomyRow.modelData.id), proposed)
                                    }
                                }
                                onActiveFocusChanged: {
                                    if (!activeFocus && taxonomyRow.editing) {
                                        text = taxonomyRow.originalName
                                        taxonomyRow.editing = false
                                    }
                                }
                                Keys.onEscapePressed: event => {
                                    text = taxonomyRow.originalName
                                    taxonomyRow.editing = false
                                    event.accepted = true
                                }
                            }

                            Item { Layout.fillWidth: true }
                            Label {
                                visible: !root.compact
                                text: qsTr("%1 direct / %2 total")
                                          .arg(taxonomyRow.modelData.directCount)
                                          .arg(taxonomyRow.modelData.totalCount)
                                color: "#738078"
                                font.pixelSize: 10
                            }
                        }

                        Label {
                            Layout.fillWidth: true
                            visible: text.length > 0 && !taxonomyRow.editing
                            text: taxonomyRow.modelData.description
                            color: "#748078"
                            font.pixelSize: 11
                            elide: Text.ElideRight
                        }
                        Label {
                            Layout.fillWidth: true
                            visible: root.compact && !taxonomyRow.editing
                            text: qsTr("%1 direct / %2 total")
                                      .arg(taxonomyRow.modelData.directCount)
                                      .arg(taxonomyRow.modelData.totalCount)
                            color: "#829087"
                            font.pixelSize: 10
                        }
                    }

                    Button {
                        id: actionButton
                        Layout.preferredWidth: 42
                        Layout.preferredHeight: 40
                        text: "..."
                        enabled: !root.taxonomy.busy
                        Accessible.name: qsTr("Actions for %1").arg(taxonomyRow.modelData.name)
                        onClicked: actionMenu.popup()

                        Menu {
                            id: actionMenu
                            MenuItem {
                                text: qsTr("Add child")
                                onTriggered: root.openCreate(
                                                 Number(taxonomyRow.modelData.id),
                                                 taxonomyRow.modelData.name)
                            }
                            MenuItem {
                                text: qsTr("Rename")
                                onTriggered: {
                                    taxonomyRow.originalName = taxonomyRow.modelData.name
                                    nameEditor.text = taxonomyRow.modelData.name
                                    taxonomyRow.editing = true
                                    nameEditor.forceActiveFocus()
                                    nameEditor.selectAll()
                                }
                            }
                            MenuItem {
                                text: qsTr("Move")
                                onTriggered: root.openMove(taxonomyRow.modelData)
                            }
                            MenuSeparator {}
                            MenuItem {
                                text: qsTr("Delete")
                                onTriggered: root.openDelete(taxonomyRow.modelData)
                            }
                        }
                    }
                }
            }

            ScrollBar.vertical: ScrollBar {}
        }
    }

    BusyIndicator {
        anchors.centerIn: parent
        running: root.taxonomy.loading && root.taxonomy.nodeCount === 0
        visible: running
    }

    Label {
        anchors.centerIn: parent
        visible: !root.taxonomy.loading && !root.taxonomy.hasError
                 && root.taxonomy.nodeCount === 0
        text: qsTr("No %1 yet").arg(root.taxonomy.title.toLowerCase())
        color: "#50675c"
        font.family: Theme.displayFontFamily
        font.pixelSize: 23
    }

    Dialog {
        id: createDialog
        anchors.centerIn: parent
        modal: true
        width: Math.min(root.width - 28, 460)
        title: root.createParentId > 0
               ? qsTr("Add below %1").arg(root.createParentName)
               : qsTr("Add top-level %1").arg(root.taxonomy.title.toLowerCase())
        standardButtons: Dialog.NoButton

        ColumnLayout {
            width: parent.width
            spacing: 12
            TextField {
                id: createName
                Layout.fillWidth: true
                placeholderText: qsTr("Name")
                onAccepted: createConfirm.clicked()
            }
            TextArea {
                id: createDescription
                Layout.fillWidth: true
                Layout.preferredHeight: 84
                placeholderText: qsTr("Description (optional)")
                wrapMode: TextEdit.Wrap
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Button { text: qsTr("Cancel"); onClicked: createDialog.close() }
                Button {
                    id: createConfirm
                    text: qsTr("Create")
                    enabled: createName.text.trim().length > 0
                    onClicked: {
                        root.taxonomy.createNode(createName.text,
                                                 createDescription.text,
                                                 root.createParentId)
                        createDialog.close()
                    }
                }
            }
        }
    }

    Dialog {
        id: moveDialog
        anchors.centerIn: parent
        modal: true
        width: Math.min(root.width - 28, 460)
        title: qsTr("Move taxonomy item")
        standardButtons: Dialog.NoButton

        ColumnLayout {
            width: parent.width
            spacing: 12
            Label {
                Layout.fillWidth: true
                text: qsTr("Choose the new parent. Top level removes the current parent.")
                color: "#68766e"
                wrapMode: Text.WordWrap
            }
            Button {
                id: moveParentButton
                Layout.fillWidth: true
                text: {
                    for (let i = 0; i < root.moveOptions.length; ++i) {
                        if (Number(root.moveOptions[i].id) === root.moveParentId)
                            return root.moveOptions[i].name
                    }
                    return qsTr("Top level")
                }
                onClicked: moveParentMenu.popup()
                Menu {
                    id: moveParentMenu
                    width: moveParentButton.width
                    Repeater {
                        model: root.moveOptions
                        delegate: MenuItem {
                            id: moveParentItem
                            required property var modelData
                            text: modelData.name
                            checkable: true
                            checked: Number(modelData.id) === root.moveParentId
                            onTriggered: root.moveParentId = Number(modelData.id)
                        }
                    }
                }
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Button { text: qsTr("Cancel"); onClicked: moveDialog.close() }
                Button {
                    text: qsTr("Move")
                    onClicked: {
                        root.taxonomy.moveNode(root.moveNodeId, root.moveParentId)
                        moveDialog.close()
                    }
                }
            }
        }
    }

    Dialog {
        id: deleteDialog
        anchors.centerIn: parent
        modal: true
        width: Math.min(root.width - 28, 460)
        title: qsTr("Delete %1?").arg(root.deleteNodeName)
        standardButtons: Dialog.NoButton

        ColumnLayout {
            width: parent.width
            spacing: 14
            Label {
                Layout.fillWidth: true
                text: root.deleteHasChildren
                      ? qsTr("Its children will move to the deleted item's parent.")
                      : qsTr("This taxonomy item will be removed permanently.")
                color: "#6f5c51"
                wrapMode: Text.WordWrap
            }
            RowLayout {
                Layout.fillWidth: true
                Item { Layout.fillWidth: true }
                Button { text: qsTr("Cancel"); onClicked: deleteDialog.close() }
                Button {
                    text: qsTr("Delete")
                    onClicked: {
                        root.taxonomy.deleteNode(root.deleteNodeId)
                        deleteDialog.close()
                    }
                }
            }
        }
    }
}
