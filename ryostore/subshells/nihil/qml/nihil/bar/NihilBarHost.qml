pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Wayland
import shell.services as Ryoku
import nihil
import "../style"

// The bar's own layer window: the Ryoku contract asks the bar scene to bring its
// own PanelWindow (chroma's bar does the same); the Frame host mounts the scene
// item but builds no surface for it. NiHiL's glass strip sits on its edge with
// the space NihilStyle computes, and the host reads the edge back for its reveal.
PanelWindow {
    id: win

    required property var modelData
    readonly property string edge: NihilStyle.barEdge

    screen: modelData
    color: "transparent"

    anchors {
        left: edge === "left"
        right: edge === "right"
        top: edge === "top"
        bottom: edge === "bottom"
    }
    exclusiveZone: NihilStyle.barSpace
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.namespace: "nihil:bar"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    Binding {
        target: Ryoku.Shells
        property: "activeBarEdge"
        value: win.edge
    }

    NihilBar {
        anchors.fill: parent
        modelData: win.modelData
    }
}
