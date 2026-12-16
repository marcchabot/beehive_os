pragma ComponentBehavior: Bound

import "../shared/lock"
import "../shared/mascot"
import "../shared/regionSelector"
import "../shared/overlay"

import QtQuick
import Quickshell
import nihil
import common
import services
import "../services/deferred"
import polkit
import dock

// What NiHiL loads after the first frame: the dock, Polkit, the lock and the shared tools it wears as they are. The bar and
// its pages live on the sheet (stage/).
Item {
    id: root

    // Frame Host passes { modelData: screen } even to container roots (qslog: "Cannot assign to non-existent modelData").
    required property var modelData
    readonly property var screen: modelData

    // Family parts the ENGINE's shell.qml mounts on yang (iNiR): settingsHost, style,
    // config, layout, familyTransition. The ryoku store engine does not, so the bundle
    // must load them itself or Settings/Dark/theme stay dead.
    component FamilyPartLoader: LazyLoader {
        required property string part
        property bool when: true
        // Prefer the engine's part map; fall back to the bundle's own files so the
        // parts mount even when plugin.json did not reach the module root.
        readonly property url engineUrl: part.length > 0 ? Plugins.part(Plugins.active, part) : ""
        readonly property url localUrl: Qt.resolvedUrl(part)
        readonly property string url: engineUrl.length > 0 ? engineUrl : (part.length > 0 ? String(localUrl) : "")
        readonly property bool wanted: when && url.length > 0
        source: wanted ? url : ""
        active: wanted
    }
    FamilyPartLoader { part: "NihilFamilyStyle.qml"; when: Config.ready }
    FamilyPartLoader { part: "NihilConfigSchema.qml"; when: Config.ready }
    FamilyPartLoader { part: "NihilLayout.qml"; when: Config.ready }
    FamilyPartLoader { part: "NihilFamilyTransition.qml"; when: Config.ready }
    FamilyPartLoader { part: "settings/NihilSettingsHost.qml"; when: Config.ready }

    component DeferredPanelLoader: LazyLoader {
        required property string identifier
        property bool extraCondition: true
        readonly property bool wanted: Config.ready && (Config.options?.enabledPanels ?? []).includes(identifier) && extraCondition
        loading: wanted && GlobalStates.shellEntryReady
        activeAsync: wanted && GlobalStates.deferredPanelsReady
    }

    component OnDemandPanelLoader: LazyLoader {
        id: onDemandLoader
        required property string identifier
        required property bool open
        property int closeGraceMs: 400
        property bool resident: open
        property Timer closeGrace: Timer {
            interval: onDemandLoader.closeGraceMs
            onTriggered: onDemandLoader.resident = onDemandLoader.open
        }
        readonly property bool enabledPanel: Config.ready && (Config.options?.enabledPanels ?? []).includes(identifier)
        onOpenChanged: {
            if (open) { closeGrace.stop(); resident = true }
            else closeGrace.restart()
        }
        loading: enabledPanel && resident
        activeAsync: enabledPanel && GlobalStates.deferredPanelsReady && resident
    }

    // Arranging the desktop: the pill, the shelf and the chosen widget's keys over the card; held a beat after Done so
    // the card can grow back.
    OnDemandPanelLoader { identifier: "nBackground"; open: GlobalStates.widgetEditMode; closeGraceMs: 900; source: "./edit/NihilEditDesk.qml" }
    // The dock answers to its own switch in Settings, so a NiHiL set up before it existed gets it too.
    LazyLoader {
        readonly property bool wanted: Config.ready && (Config.options?.nihil?.modules?.dock ?? true)
        loading: wanted && GlobalStates.shellEntryReady
        activeAsync: wanted && GlobalStates.deferredPanelsReady
        component: NihilDock {}
    }
    DeferredPanelLoader { identifier: "nPolkit"; component: NihilPolkit {} }
    DeferredPanelLoader { identifier: "nLock"; component: Lock {} }

    // The welcome at startup is the plugin.json part `greeting`: the base builds it first, before these.
    OnDemandPanelLoader { identifier: "iiCheatsheet"; open: GlobalStates.cheatsheetOpen; source: Plugins.baseUrl("shared/cheatsheet/Cheatsheet.qml") }
    OnDemandPanelLoader { identifier: "iiOnScreenKeyboard"; open: GlobalStates.oskOpen; source: Plugins.baseUrl("shared/onScreenKeyboard/OnScreenKeyboard.qml") }
    OnDemandPanelLoader { identifier: "iiOverlay"; open: OverlayContext.wanted ?? (GlobalStates.overlayOpen || OverlayContext.hasPinnedWidgets || OverlayContext.nativeDialogOpen); source: Plugins.baseUrl("shared/overlay/Overlay.qml") }
    DeferredPanelLoader { identifier: "iiRegionSelector"; component: RegionSelector {} }
    OnDemandPanelLoader { identifier: "iiRecordingOsd"; open: RecorderStatus.isRecording; closeGraceMs: 250; source: Plugins.baseUrl("shared/recordingOsd/RecordingOsd.qml") }
    OnDemandPanelLoader { identifier: "iiShellUpdate"; open: ShellUpdates.overlayOpen; closeGraceMs: 250; source: Plugins.baseUrl("shared/shellUpdate/ShellUpdateOverlay.qml") }
    DeferredPanelLoader { identifier: "iiMascotCompanion"; extraCondition: (Config.options?.mascot?.enable ?? false) && (Config.options?.mascot?.companion?.enable ?? true); component: MascotCompanion {} }
}
