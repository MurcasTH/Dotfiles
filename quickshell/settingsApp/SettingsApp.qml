import Quickshell
import QtQuick
import Quickshell.Io
import Qt.labs.folderlistmodel
import QtQml

import qs.settingsApp.Modules as Modules

FloatingWindow {
    id: settingsWindow

    // Hyprland can match title for window rules
    title: "qs-settingsapp"
    color: "transparent"

    implicitWidth: 800
    implicitHeight: 600

    visible: false

    Rectangle {
        anchors.fill: parent
        color: "#1a1b26"
        radius: 16
        border.color: "#414868"
        border.width: 1

        Modules.ElementsMenu {
            elementsModel: settingsElementsModel
        }
    }

    IpcHandler {
        target: "settings"

        function toggle(): string {
            settingsWindow.visible = !settingsWindow.visible;
            return "settings visible = " + settingsWindow.visible;
        }

        function open(): string {
            settingsWindow.visible = true;
            return "settings visible = " + settingsWindow.visible;
        }

        function hide(): string {
            settingsWindow.visible = false;
            return "settings visible = " + settingsWindow.visible;
        }
    }

    FolderListModel {
        id: settingsElementsModel

        folder: Qt.resolvedUrl("./Elements/")
        nameFilters: ["*.qml"]
        showHidden: false
        showDirs: false
        showFiles: true
    }
}
