pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

// Embedded defaults for the niHIL subshell shim. The 47 `nihil.*` paths are
// persisted in ~/.config/ryoku/subshells/nihil/config.json; every other
// namespace read by NiHiL (background, lock, hub, mascot, time, apps, ...)
// is read-only here and served from these defaults.
Singleton {
    id: root

    readonly property var defaults: ({
        nihil: {
            apps: { names: {} },
            results: { fuzzy: true, includeSettings: true },
            search: { maxRows: 8 },
            overview: { escapeKey: "Escape", highlight: true },
            motion: { open: true, speed: 1.0 },
            panel: { screenList: [], visibility: "auto" },
            folders: {},
            dash: { position: "bottom" },
            dock: {},
            dashboard: { sidebar: true, width: 480, height: 640 },
            widgets: {},
            modules: {
                media: {}, focus: {}, appGrid: {}, panel: {}, dock: {}, dash: {}
            },
            lock: {
                blur: true, blurRadius: 24, dim: 0.4,
                showBattery: true, showDate: true
            },
            notifications: { position: "top-right", maxVisible: 5 },
            osd: { position: "center", holdMs: 1200 },
            backdrop: { pattern: "none", variation: 0, glow: false },
            settings: { overlay: true, density: "comfortable", sidebarWidth: 240 },
            look: { illustratedEmptyStates: true }
        },
        background: {
            enableAnimation: true,
            multiMonitor: { enable: false },
            widgets: {
                editGrid: { snap: true },
                monthCalendar: { weekStart: 1 }
            }
        },
        lock: {
            enableAnimation: true,
            security: { requirePasswordToPower: false }
        },
        hub: { view: "grid", sort: "name" },
        mascot: { enable: false, companion: { enable: false } },
        time: { format: "HH:mm" },
        apps: { pinned: [] },
        enabledPanels: ["nBar"],
        performance: {},
        appearance: { typography: { mainFont: "sans-serif" } },
        wallhaven: { enable: false, limit: 20 },
        bootGreeting: { showDate: true, showWeather: true }
    })

    // Flattened map of "a.b.c" -> default value, for path checks.
    readonly property var flatPaths: {
        const out = ({})
        const walk = (node, prefix) => {
            for (const k of Object.keys(node)) {
                const v = node[k]
                const p = prefix ? prefix + "." + k : k
                if (v !== null && typeof v === "object" && !Array.isArray(v))
                    walk(v, p)
                else
                    out[p] = v
            }
        }
        walk(root.defaults, "")
        return out
    }

    function isNihilPath(path: string): bool {
        return String(path ?? "").startsWith("nihil.")
    }
}
