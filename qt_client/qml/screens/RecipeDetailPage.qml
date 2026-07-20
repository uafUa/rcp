// SPDX-License-Identifier: GPL-3.0-only

pragma ComponentBehavior: Bound

import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../components"

Item {
    id: root

    required property var backend
    readonly property var detail: backend.recipeDetail
    readonly property bool compact: width < 760
    readonly property int inset: compact ? 14 : 28
    property double displayedRecipeId: 0
    property int selectedFormIndex: 0

    focus: visible
    Keys.onReleased: event => {
        if (event.key === Qt.Key_Back || event.key === Qt.Key_Escape) {
            backend.backFromDetail()
            event.accepted = true
        }
    }
    onVisibleChanged: if (visible) forceActiveFocus()

    Connections {
        target: root.detail
        function onChanged() {
            if (!root.detail.loading && root.detail.recipeId !== root.displayedRecipeId) {
                root.displayedRecipeId = root.detail.recipeId
                scroller.contentItem.contentY = 0
            }
            const forms = root.detail.bakingForms
            root.selectedFormIndex = 0
            for (let index = 0; index < forms.length; ++index) {
                if (Number(forms[index].id) === root.detail.selectedBakingFormId) {
                    root.selectedFormIndex = index
                    break
                }
            }
        }
    }

    Rectangle {
        anchors.fill: parent
        color: "#f4f0e7"
    }

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        height: root.compact ? 66 : 80
        color: "#1f4538"
        z: 2

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: root.inset
            anchors.rightMargin: root.inset
            spacing: 12

            RoundButton {
                id: backButton
                text: "\u2039"
                font.pixelSize: 34
                Accessible.name: root.backend.hasDetailParent
                                 ? qsTr("Back to parent recipe")
                                 : qsTr("Back to recipe library")
                onClicked: root.backend.backFromDetail()
                background: Rectangle {
                    radius: width / 2
                    color: "#345f50"
                    border.width: 1
                    border.color: "#6f9184"
                }
                contentItem: Label {
                    text: backButton.text
                    color: "#fff8e9"
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0
                Label {
                    Layout.fillWidth: true
                    text: root.detail.title.length > 0
                          ? root.detail.title : qsTr("Recipe")
                    color: "#fff8e9"
                    font.family: Theme.displayFontFamily
                    font.pixelSize: root.compact ? 23 : 29
                    font.weight: Font.DemiBold
                    elide: Text.ElideRight
                }
                Label {
                    Layout.fillWidth: true
                    visible: !root.compact
                    text: root.backend.hasDetailParent
                          ? qsTr("Sub-recipe detail") : qsTr("Recipe detail")
                    color: "#bdd0c5"
                    font.pixelSize: 12
                }
            }

            StatusPill { connectionStatus: root.backend.connectionState }
        }
    }

    ScrollView {
        id: scroller
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        anchors.topMargin: root.compact ? 66 : 80
        clip: true
        ScrollBar.horizontal.policy: ScrollBar.AlwaysOff

        Column {
            id: content
            readonly property real innerWidth: width - padding * 2
            width: Math.min(scroller.availableWidth, 1120)
            x: Math.max(0, (scroller.availableWidth - width) / 2)
            padding: root.inset
            spacing: root.compact ? 16 : 22

            GridLayout {
                width: content.innerWidth
                columns: root.compact ? 1 : 2
                columnSpacing: 28
                rowSpacing: 18

                Rectangle {
                    Layout.fillWidth: true
                    Layout.preferredWidth: root.compact
                                           ? content.innerWidth
                                           : (content.innerWidth - 28) / 2
                    Layout.preferredHeight: root.compact ? 230 : 330
                    radius: 20
                    clip: true
                    gradient: Gradient {
                        GradientStop { position: 0; color: "#dbe7d6" }
                        GradientStop { position: 1; color: "#ead8bb" }
                    }

                    Image {
                        anchors.fill: parent
                        source: root.detail.photoSource
                        asynchronous: true
                        fillMode: Image.PreserveAspectCrop
                        visible: status === Image.Ready
                    }

                    Label {
                        anchors.centerIn: parent
                        visible: root.detail.photoSource.length === 0
                        text: qsTr("No photograph")
                        color: "#617166"
                    }
                }

                ColumnLayout {
                    Layout.fillWidth: true
                    Layout.preferredWidth: root.compact
                                           ? content.innerWidth
                                           : (content.innerWidth - 28) / 2
                    Layout.fillHeight: true
                    spacing: 12

                    Label {
                        Layout.fillWidth: true
                        text: root.detail.title
                        color: "#20362e"
                        font.family: Theme.displayFontFamily
                        font.pixelSize: root.compact ? 30 : 40
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.description
                        color: "#657169"
                        font.pixelSize: 15
                        lineHeight: 1.18
                        wrapMode: Text.WordWrap
                    }

                    Flow {
                        Layout.fillWidth: true
                        spacing: 8

                        Repeater {
                            model: [root.detail.category, root.detail.difficulty,
                                    root.detail.servings, root.detail.temperature]
                            delegate: Rectangle {
                                id: factChip
                                required property string modelData
                                visible: modelData.length > 0
                                width: factLabel.implicitWidth + 22
                                height: visible ? 32 : 0
                                radius: 16
                                color: "#e4ece0"
                                border.width: 1
                                border.color: "#bdcbbd"
                                Label {
                                    id: factLabel
                                    anchors.centerIn: parent
                                    text: factChip.modelData
                                    color: "#315143"
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.timeSummary
                        color: "#9b5033"
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                        wrapMode: Text.WordWrap
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.yieldDescription
                        color: "#657169"
                        font.pixelSize: 13
                        wrapMode: Text.WordWrap
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.tags
                        color: "#6d776f"
                        font.pixelSize: 12
                        wrapMode: Text.WordWrap
                    }

                    Item { Layout.fillHeight: true }
                }
            }

            Rectangle {
                width: content.innerWidth
                height: scalingColumn.implicitHeight + 28
                radius: 18
                color: "#fffaf2"
                border.width: 1
                border.color: "#ded5c6"
                visible: root.detail.canScale

                ColumnLayout {
                    id: scalingColumn
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.top: parent.top
                    anchors.margins: 14
                    spacing: 8

                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 12
                        Label {
                            Layout.fillWidth: true
                            text: qsTr("Scale for another baking form")
                            color: "#20362e"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }
                        BusyIndicator {
                            running: root.detail.scaling
                            visible: running
                            Layout.preferredWidth: 28
                            Layout.preferredHeight: 28
                        }
                    }

                    Button {
                        id: formSelectorButton
                        Layout.fillWidth: true
                        enabled: !root.detail.scaling
                        text: {
                            const forms = root.detail.bakingForms
                            if (forms.length === 0 || root.selectedFormIndex >= forms.length)
                                return qsTr("Choose a baking form")
                            return forms[root.selectedFormIndex].label
                        }
                        Accessible.name: qsTr("Choose a baking form: %1").arg(text)
                        onClicked: formMenu.popup()

                        Menu {
                            id: formMenu
                            width: formSelectorButton.width

                            Repeater {
                                model: root.detail.bakingForms

                                delegate: MenuItem {
                                    id: formMenuItem
                                    required property var modelData
                                    required property int index
                                    text: formMenuItem.modelData.label
                                    checkable: true
                                    checked: index === root.selectedFormIndex
                                    onTriggered: {
                                        root.selectedFormIndex = index
                                        root.backend.scaleCurrentRecipe(
                                                    Number(formMenuItem.modelData.id))
                                    }
                                }
                            }
                        }
                    }

                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.scalingFactor
                        color: "#b65d38"
                        font.weight: Font.DemiBold
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.scalingAdjustment
                        color: "#4f6559"
                        wrapMode: Text.WordWrap
                    }
                    Label {
                        Layout.fillWidth: true
                        visible: text.length > 0
                        text: root.detail.scalingWarnings
                        color: "#9b5033"
                        wrapMode: Text.WordWrap
                    }
                }
            }

            Label {
                width: content.innerWidth
                text: qsTr("Ingredients")
                color: "#20362e"
                font.family: Theme.displayFontFamily
                font.pixelSize: root.compact ? 28 : 32
                font.weight: Font.DemiBold
            }

            Column {
                width: content.innerWidth
                spacing: 8

                Repeater {
                    model: root.detail.ingredients
                    delegate: Column {
                        id: ingredientDelegate
                        required property var modelData
                        width: parent.width
                        spacing: 7

                        Label {
                            width: parent.width
                            visible: ingredientDelegate.modelData.showSection
                            height: visible ? implicitHeight : 0
                            text: ingredientDelegate.modelData.section
                            color: "#9b5033"
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                            topPadding: 7
                        }

                        Rectangle {
                            width: parent.width
                            height: Math.max(62, ingredientRow.implicitHeight + 22)
                            radius: 14
                            color: ingredientDelegate.modelData.isSubRecipe
                                   ? "#e5efe5" : "#fffdf8"
                            border.width: 1
                            border.color: ingredientDelegate.modelData.isSubRecipe
                                          ? "#9db6a0" : "#ded7ca"

                            RowLayout {
                                id: ingredientRow
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.verticalCenter: parent.verticalCenter
                                anchors.margins: 12
                                spacing: 12

                                ColumnLayout {
                                    Layout.preferredWidth: root.compact ? 70 : 104
                                    spacing: 1
                                    Label {
                                        Layout.fillWidth: true
                                        text: ingredientDelegate.modelData.quantity
                                              + (ingredientDelegate.modelData.unit.length > 0
                                                 ? " " + ingredientDelegate.modelData.unit : "")
                                        color: ingredientDelegate.modelData.scaled
                                               ? "#2d6a4f" : "#20362e"
                                        font.weight: Font.Bold
                                        wrapMode: Text.WordWrap
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        visible: ingredientDelegate.modelData.showOriginal
                                        text: qsTr("was %1 %2")
                                            .arg(ingredientDelegate.modelData.originalQuantity)
                                            .arg(ingredientDelegate.modelData.unit)
                                        color: "#768079"
                                        font.pixelSize: 10
                                        wrapMode: Text.WordWrap
                                    }
                                }

                                ColumnLayout {
                                    Layout.fillWidth: true
                                    spacing: 2
                                    Label {
                                        Layout.fillWidth: true
                                        text: ingredientDelegate.modelData.subRecipeName.length > 0
                                              ? ingredientDelegate.modelData.subRecipeName
                                              : ingredientDelegate.modelData.name
                                        color: "#263d34"
                                        font.pixelSize: 15
                                        font.weight: ingredientDelegate.modelData.isSubRecipe
                                                     ? Font.DemiBold : Font.Normal
                                        wrapMode: Text.WordWrap
                                    }
                                    Label {
                                        Layout.fillWidth: true
                                        visible: text.length > 0
                                        text: ingredientDelegate.modelData.notes
                                        color: "#6d776f"
                                        font.pixelSize: 12
                                        wrapMode: Text.WordWrap
                                    }
                                }

                                Label {
                                    visible: ingredientDelegate.modelData.isSubRecipe
                                    text: qsTr("Open  >")
                                    color: "#b65d38"
                                    font.weight: Font.DemiBold
                                }
                            }

                            Button {
                                anchors.fill: parent
                                visible: ingredientDelegate.modelData.isSubRecipe
                                         && Number(ingredientDelegate.modelData.subRecipeId) > 0
                                Accessible.name: qsTr("Open %1 sub-recipe")
                                    .arg(ingredientDelegate.modelData.subRecipeName)
                                onClicked: root.backend.openSubRecipe(
                                               Number(ingredientDelegate.modelData.subRecipeId))
                                background: Item {}
                                contentItem: Item {}
                            }
                        }
                    }
                }
            }

            Label {
                width: content.innerWidth
                text: qsTr("Instructions")
                color: "#20362e"
                font.family: Theme.displayFontFamily
                font.pixelSize: root.compact ? 28 : 32
                font.weight: Font.DemiBold
                topPadding: 4
            }

            Column {
                width: content.innerWidth
                spacing: 10

                Repeater {
                    model: root.detail.instructions
                    delegate: Rectangle {
                        id: instructionDelegate
                        required property var modelData
                        width: parent.width
                        height: Math.max(76, instructionRow.implicitHeight + 26)
                        radius: 16
                        color: "#fffdf8"
                        border.width: 1
                        border.color: "#ded7ca"

                        RowLayout {
                            id: instructionRow
                            anchors.left: parent.left
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            anchors.margins: 13
                            spacing: 13

                            Rectangle {
                                Layout.preferredWidth: 38
                                Layout.preferredHeight: 38
                                radius: 19
                                color: "#d36d43"
                                Label {
                                    anchors.centerIn: parent
                                    text: instructionDelegate.modelData.step
                                    color: "white"
                                    font.weight: Font.Bold
                                }
                            }

                            Label {
                                Layout.fillWidth: true
                                text: instructionDelegate.modelData.description
                                color: "#263d34"
                                font.pixelSize: 15
                                lineHeight: 1.16
                                wrapMode: Text.WordWrap
                            }

                            Label {
                                visible: text.length > 0
                                text: instructionDelegate.modelData.duration
                                color: "#9b5033"
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                            }
                        }
                    }
                }
            }

            Column {
                width: content.innerWidth
                spacing: 10
                visible: root.detail.importProvenance.length > 0
                         || root.detail.originalMedia.length > 0

                Label {
                    width: parent.width
                    text: qsTr("Import provenance")
                    color: "#20362e"
                    font.family: Theme.displayFontFamily
                    font.pixelSize: root.compact ? 28 : 32
                    font.weight: Font.DemiBold
                    topPadding: 4
                }

                Rectangle {
                    width: parent.width
                    height: provenanceColumn.implicitHeight + 26
                    visible: root.detail.importProvenance.length > 0
                    radius: 16
                    color: "#e8eee8"
                    border.width: 1
                    border.color: "#b6c6b8"

                    ColumnLayout {
                        id: provenanceColumn
                        anchors.fill: parent
                        anchors.margins: 13
                        Label {
                            text: qsTr("Stored import metadata")
                            color: "#315143"
                            font.weight: Font.DemiBold
                        }
                        Label {
                            Layout.fillWidth: true
                            text: root.detail.importProvenance
                            color: "#5e6d65"
                            font.pixelSize: 12
                            wrapMode: Text.WrapAnywhere
                        }
                    }
                }

                Repeater {
                    model: root.detail.originalMedia
                    delegate: Rectangle {
                        id: mediaReference
                        required property var modelData
                        width: parent.width
                        height: mediaReferenceColumn.implicitHeight + 24
                        radius: 14
                        color: "#fffaf2"
                        border.width: 1
                        border.color: "#ded5c6"

                        ColumnLayout {
                            id: mediaReferenceColumn
                            anchors.fill: parent
                            anchors.margins: 12
                            spacing: 4
                            RowLayout {
                                Layout.fillWidth: true
                                Label {
                                    Layout.fillWidth: true
                                    text: mediaReference.modelData.title
                                    color: "#263d34"
                                    font.weight: Font.DemiBold
                                    wrapMode: Text.WordWrap
                                }
                                Label {
                                    text: mediaReference.modelData.status
                                    color: mediaReference.modelData.linked
                                           ? "#2d6a4f" : "#9b5033"
                                    font.pixelSize: 11
                                    font.weight: Font.DemiBold
                                }
                            }
                            Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: mediaReference.modelData.location
                                color: "#6d776f"
                                font.pixelSize: 11
                                wrapMode: Text.WrapAnywhere
                            }
                            Label {
                                Layout.fillWidth: true
                                visible: text.length > 0
                                text: mediaReference.modelData.description
                                color: "#5e6d65"
                                font.pixelSize: 12
                                wrapMode: Text.WordWrap
                            }
                        }
                    }
                }
            }

            Item { width: 1; height: 18 }
        }
    }

    Rectangle {
        anchors.fill: parent
        visible: root.detail.loading || root.detail.hasError
        color: "#f4f0e7e8"
        z: 5

        Column {
            anchors.centerIn: parent
            width: Math.min(parent.width - 40, 440)
            spacing: 14

            BusyIndicator {
                anchors.horizontalCenter: parent.horizontalCenter
                running: root.detail.loading
                visible: running
            }
            Label {
                width: parent.width
                text: root.detail.hasError
                      ? root.detail.errorMessage : qsTr("Loading recipe...")
                color: root.detail.hasError ? "#9b5033" : "#294238"
                font.pixelSize: 17
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }
            Button {
                anchors.horizontalCenter: parent.horizontalCenter
                visible: root.detail.hasError
                text: qsTr("Back")
                onClicked: root.backend.backFromDetail()
            }
        }
    }
}
