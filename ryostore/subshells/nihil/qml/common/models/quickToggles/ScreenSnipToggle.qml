import QtQuick
import Quickshell
import nihil
import services
import common
import "../../functions"
import "../../widgets"

QuickToggleModel {
    name: Translation.tr("Screen snip")
    hasStatusText: false
    toggled: false
    icon: "screenshot_region"

    mainAction: () => {
        GlobalStates.sidebarRightOpen = false;
        delayedActionTimer.start();
    }
    Timer {
        id: delayedActionTimer
        interval: 300
        repeat: false
        onTriggered: {
            ShellExec.ipc("region", "screenshot");
        }
    }

    tooltipText: Translation.tr("Screen snip")
}
