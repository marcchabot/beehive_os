pragma ComponentBehavior: Bound

import nihil
import QtQuick
import Quickshell
import services
import common
import "../style"
import "NihilOptions.js" as Options

// NiHiL's Settings while it is the one in use: its page names for everyone who opens a page by name, and the overlay
// when Settings opens over the desktop (`nihil.settings.overlay`).
Scope {
    id: root

    readonly property bool overlay: Config.options?.nihil?.settings?.overlay ?? false
    // Loaded from its opening until it has folded away.
    property bool held: false
    Connections {
        target: GlobalStates
        function onSettingsOverlayOpenChanged(): void {
            if (GlobalStates.settingsOverlayOpen) {
                release.stop()
                root.held = true
            } else {
                release.restart()
            }
        }
    }
    Timer {
        id: release
        interval: NihilStyle.durationRecede + 60
        onTriggered: root.held = false
    }

    Binding {
        target: GlobalStates
        property: "settingsPageKeys"
        value: Options.pages.map(page => page.id)
    }
    Component.onDestruction: GlobalStates.settingsPageKeys = []

    LazyLoader {
        active: root.overlay && (GlobalStates.settingsOverlayOpen || root.held)

        component: NPopup {
            id: popup

            open: GlobalStates.settingsOverlayOpen
            namespace: "nihilSettings"
            keyboardEnabled: !view.pickingAccent
            blurPieces: [card.region]
            onDismissed: GlobalStates.settingsOverlayOpen = false

            // A page asked for by name or number; taken once, so a plain opening later comes back where it was left.
            function follow(): void {
                const key = GlobalStates.settingsOverlayRequestedKey
                const page = GlobalStates.settingsOverlayRequestedPage
                if (key.length === 0 && page < 0) return
                view.goTo(key.length > 0 ? key : page)
                GlobalStates.settingsOverlayRequestedKey = ""
                GlobalStates.settingsOverlayRequestedPage = -1
            }
            Component.onCompleted: {
                view.recall()
                popup.follow()
            }
            onOpenChanged: if (!popup.open) { view.closeAccentPicker(); view.remember() }

            Connections {
                target: GlobalStates
                function onSettingsOverlayRequestedKeyChanged() { popup.follow() }
                function onSettingsOverlayRequestedPageChanged() { popup.follow() }
            }
            Binding {
                target: GlobalStates
                property: "settingsOverlayCurrentPage"
                value: view.pageIndex
            }

            // The desktop stays in sight behind a light veil, so a change shows on it as it is made.
            Rectangle {
                anchors.fill: parent
                color: Qt.alpha(NihilStyle.background, 0.38)
            }

            NGlass {
                id: card
                anchors.centerIn: parent
                width: Math.min(NihilStyle.s(1260), parent.width - NihilStyle.s(96))
                height: Math.min(NihilStyle.s(830), parent.height - NihilStyle.s(96))
                radius: NihilStyle.radiusWindow
                tint: Qt.alpha(NihilStyle.glassBase, Math.max(0.86, NihilStyle.glassOpacity))

                // A click on the card's own glass stays in it.
                MouseArea { anchors.fill: parent }

                NihilSettingsView {
                    id: view
                    anchors.fill: parent
                    windowed: false
                    focus: true
                    onCloseRequested: GlobalStates.settingsOverlayOpen = false
                    onWindowRequested: key => {
                        Quickshell.execDetached(["env", "QS_SETTINGS_PAGE=" + key, Quickshell.shellPath("scripts/inir"), "settings-window"])
                        GlobalStates.setSettingsOverlay(false)
                        GlobalStates.settingsOverlayOpen = false
                    }
                }
            }
        }
    }
}
