pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel

Rectangle {
    id: root
    anchors.left: parent.left
    anchors.top: parent.top
    anchors.bottom: parent.bottom
    anchors.margins: 8

    implicitWidth: 200

    color: "#1a1b26"
    radius: 16
    border.color: "#414868"
    border.width: 1

    required property FolderListModel elementsModel

    ListView {
        id: elementMenu
        anchors.fill: parent
        anchors.margins: 8

        focus: true

        model: root.elementsModel

        delegate: Rectangle {
            id: row
            required property string fileBaseName
            required property int index

            width: ListView.view.width
            height: 36
            radius: 6
            color: ListView.isCurrentItem ? "#565f89" : hover.hovered ? "#414686" : "transparent"

            Behavior on color {
                ColorAnimation {
                    duration: 120
                }
            }

            HoverHandler {
                id: hover
            }

            TapHandler {
                onTapped: {
                    elementMenu.currentIndex = row.index;
                    elementMenu.forceActiveFocus();
                }
            }

            Text {
                anchors.fill: parent
                anchors.leftMargin: 10
                text: row.fileBaseName
                color: "#ffffff"

                verticalAlignment: Text.AlignVCenter
            }
        }
    }
}
