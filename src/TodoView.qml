import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtMultimedia
import QtCore

import Focacciat

// https://github.com/rohanrajpal/QtToDoList
// https://www.youtube.com/watch?v=9BcAYDlpuT8


// TODO!!!! https://github.com/agateau/listviewdragitem/

ColumnLayout {
    id: root
    property string labelText: ""

    Label {
        text: labelText
    }
    SystemPalette {
        id: myPalette;
    }
    Item {
        id: draggableListViewRoot
        Layout.fillWidth: true
        Layout.fillHeight: true
        clip: true;

        Component {
            id: todoListViewDelegate
            Item {
                required property var model
                id: todoListViewRoot
                anchors {
                    left: parent?.left
                    right: parent?.right
                }
                height: todoListViewContent.height
                Rectangle {
                    id: todoListViewContent
                    width: todoListView.width
                    height: 32
                    color: todoListViewDragArea.held ? "yellow" : (model.active ? myPalette.highlight : myPalette.dark)
                    states: State {
                        when: todoListViewDragArea.held

                        ParentChange {
                            target: todoListViewContent
                            parent: draggableListViewRoot
                        }
                    }
                    Drag.active: todoListViewDragArea.held
                    Drag.source: todoListViewContent
                    Drag.hotSpot {
                        x: width/2
                        y: height/2
                    }
                    DropArea {
                        anchors.fill: parent
                        anchors.margins: 10

                        onEntered: (drag) => {
                            todoListView.model.moveItem(
                                drag.source.DelegateModel.itemsIndex,
                                todoListViewContent.DelegateModel.itemsIndex)
                        }
                    }

                    MouseArea {
                        onClicked: forceActiveFocus()
                        anchors.fill: parent
                        KeyNavigation.tab: textInput
                        Keys.onPressed: (event) => {
                            if (event.modifiers !== Qt.NoModifier && event.modifiers !== Qt.ShiftModifier) {
                                event.accepted = false;
                                return;
                            }
                            switch (event.key) {
                                case (Qt.Key_Return):
                                case (Qt.Key_Enter):
                                case (Qt.Key_Escape):
                                case (Qt.Key_Tab):
                                case (Qt.Key_Backtab):
                                event.accepted = false;
                                return;
                            }

                            if (event.text.length > 0) {
                                textInput.forceActiveFocus();
                                textInput.text += event.text;
                                event.accepted = true;
                            } else { event.accepted = false; }
                        }
                    }
                    RowLayout {
                        id: todoDelegateLayout
                        width: parent.width - 15
                        anchors.verticalCenter: parent.verticalCenter

                        Rectangle {
                            width: 20; height: 32
                            color: "#20000000"
                            MouseArea {
                                id: todoListViewDragArea

                                property bool held: false

                                anchors.fill: parent
                                height: todoListViewContent.height
                                drag.target: held ? todoListViewContent : undefined
                                drag.axis: Drag.YAxis
                                onPressed: held = true
                                onReleased: held = false
                            }
                            Label {
                                anchors.centerIn: parent
                                text: "\u283F"
                            }
                        }
                        CheckBox {
                            id: doneCheckbox
                            checked: model.item.done
                            onClicked: model.item.done = checked
                        }
                        TextInput {
                            id: textInput
                            Layout.fillWidth: true
                            clip: true
                            onEditingFinished: model.item.description = text
                            text: model.item.description
                            focusPolicy: Qt.StrongFocus
                            KeyNavigation.backtab: doneCheckbox // otherwise might go to general item focus
                        }
                        TimeInput {
                            visible: todoDelegateLayout.width > 175
                            time: model.item.timeEstimate / 1000
                            onEditingFinished: model.item.timeEstimate = time * 1000
                            editorFlags: AbstractTimeInput.NoSeconds
                        }
                        Label {
                            visible: todoDelegateLayout.width > 230
                            text: FormatUtils.msToTime(model.item.timeRemaining)
                            font.features: { "tnum": true }
                        }
                        ComboBox {
                            visible: todoDelegateLayout.width > 340
                            displayText: todoListViewRoot.model.blocklistIndex.valid ? todoListViewRoot.model.blocklistIndex.data(BlocklistManager.NameRole) : "None"
                            focusPolicy: Qt.TabFocus
                            popup: Menu {
                                id: todoListViewComboboxPopup
                                popupType: Popup.Native
                                MenuItem {
                                    text: "None"
                                    onTriggered: todoListViewRoot.model.blocklistIndex = GlobalState.constructInvalidQModelIndex();
                                }
                                MenuSeparator{}
                                Instantiator {
                                    id: todoListViewComboboxPopupInstantiator
                                    model: GlobalState.blocklistManager;
                                    delegate: MenuItem {
                                        text: model.name
                                        checked: todoListViewRoot.model.blocklistIndex === model.modelIndex
                                        onTriggered: todoListViewRoot.model.blocklistIndex = model.modelIndex
                                    }
                                    onObjectAdded: (index, object) => todoListViewComboboxPopup.insertItem(index+2, object) // index 1 is None, 2 is seperator
                                    onObjectRemoved: (index, object) => todoListViewComboboxPopup.removeItem(object)
                                }
                            }
                        }
                    }
                    /* not working yet
                    Item { // fix focus next
                        activeFocusOnTab: true
                        onFocusChanged: {
                            if (activeFocus) {
                                forceActiveFocus(listView.index);
                            }
                        }
                    }
                    */

                    MouseArea {
                        acceptedButtons: Qt.RightButton
                        anchors.fill: parent
                        onClicked: ()=>{model.active = !model.active; forceActiveFocus()}
                    }
                }
            }
        }

        ListView {
            id: todoListView
            anchors.fill: parent
            anchors.margins: 2
            spacing: 2
            acceptedButtons: Qt.NoButton // disable flicking
            model: GlobalState.todoModel
            delegate: todoListViewDelegate


            MouseArea {
                onClicked: forceActiveFocus()
            }

            ScrollBar.vertical: ScrollBar {
                id: scrollbar
                policy: ScrollBar.AsNeeded
                background: null
                opacity: 0
                states: [
                    State {
                        name: "active"
                        when: scrollbar.active
                        PropertyChanges { target: scrollbar; opacity: 1}
                    },
                    State {
                        name: "inactive"
                        when: !scrollbar.active
                        PropertyChanges { target: scrollbar; opacity: 0 }
                    }
                ]

                transitions: [
                    Transition {
                        from: "active"
                        to: "inactive"
                        OpacityAnimator {
                            duration: 500
                        }
                    }
                ]
            }

        }

    }

    ColumnLayout {
        Layout.alignment: Qt.AlignBottom
        RowLayout {
            Text {
                id: timeLeftInfo
                text: FormatUtils.msToTime(GlobalState.todoModel.totalTimeLeft) + qsTr(" left");
                font.features: { "tnum": true }
            }
            Text {
                Layout.fillWidth: true
                horizontalAlignment: Text.AlignRight
                text: qsTr("T: ") + Qt.formatTime(GlobalState.todoModel.finishDate, Locale.ShortFormat);
                font.features: { "tnum": true }
            }
        }
        RowLayout {
            Button {
                text: qsTr("Add")
                onClicked: GlobalState.todoModel.appendItem()
                Layout.fillWidth: true
            }
            Button {
                text: qsTr("Remove checked")
                onClicked: GlobalState.todoModel.removeCompletedItems()
                Layout.fillWidth: true
            }
        }
    }
}
