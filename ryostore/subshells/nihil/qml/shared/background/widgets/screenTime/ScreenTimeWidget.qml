pragma ComponentBehavior: Bound

import QtQuick
import shared.background.widgets
AbstractBackgroundWidget {
    id: root

    configEntryName: "screenTime"
    semanticPaletteControls: false
    widgetSurfaceEnabled: false
    needsColText: !root.familyFaced

    Loader {
        id: instrumentBody
        anchors.fill: parent
        active: !root.familyFaced
        sourceComponent: ScreenTimeInstrument { widget: root }
    }
}
