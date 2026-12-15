import QtQuick
import Quickshell
import nihil
import services
import common
import "../../functions"
import "../../widgets"

QuickToggleModel {
    name: Translation.tr("Dark Mode")
    statusText: Appearance.m3colors.darkmode ? Translation.tr("Dark") : Translation.tr("Light")

    toggled: Appearance.m3colors.darkmode
    icon: "contrast"
    
    mainAction: () => {
        MaterialThemeLoader.setDarkMode(!Appearance.m3colors.darkmode)
    }

    tooltipText: Translation.tr("Dark Mode")
}
