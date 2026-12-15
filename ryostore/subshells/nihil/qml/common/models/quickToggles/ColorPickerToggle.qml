import QtQuick
import Quickshell
import nihil
import services
import common
import "../../functions"
import "../../widgets"

QuickToggleModel {
    name: Translation.tr("Color picker")
    hasStatusText: false
    toggled: false
    icon: "colorize"

    // The picker waits for the sidebar to leave before it reads the screen.
    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        GlobalStates.screenColorPickerOpen = true;
    }

    tooltipText: Translation.tr("Color picker")
}
