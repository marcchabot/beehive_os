pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import "../common"

Singleton {
    id: root

    // Ryogami owns the actual wallpaper; the shim mirrors its state.
    readonly property FileView _wpView: FileView {
        path: `${Directories.config}/ryoku/rices/default/wallpaper.path`
        watchChanges: true
    }
    readonly property string effectiveWallpaperPath: {
        const p = String(_wpView.text() || "").trim()
        return p.length > 0 ? p : `${Directories.home}/Pictures/Wallpapers/random_wallpaper.jpg`
    }
    readonly property string effectiveWallpaperUrl: root.stillUrlFor(root.effectiveWallpaperPath)
    readonly property bool glyphs: false
    readonly property bool batteryPauseActive: false

    // Lume asks for the iNiR preview pipeline; the shim hands back the live wallpaper URL instead.
    function internalPreviewFor(monitorName = "", path = ""): string {
        return root.stillUrlFor(String(path || root.desktopWallpaperPath(String(monitorName ?? ""))))
    }

    // WallpaperLuma asks for a preview still of the wallpaper; the shim hands the same URL back.
    function stillPathFor(monitorName = "", path = ""): string {
        return String(path || root.desktopWallpaperPath(String(monitorName ?? "")))
    }

    // ThemeService asks for the theming wallpaper; the shim hands back the live one.
    function currentThemingWallpaperPath(monitorName = ""): string {
        return root.desktopWallpaperPath(String(monitorName ?? ""))
    }

    function stillUrlFor(path: string): string {
        // Identity for images; videos have no still frame in the shim.
        const clean = String(path ?? "").replace(/^file:\/\//, "")
        return clean.length > 0 ? "file://" + clean : ""
    }

    function isVideoFile(path: string): bool {
        if (!path) return false
        const lp = String(path).toLowerCase()
        return lp.endsWith(".mp4") || lp.endsWith(".webm") || lp.endsWith(".mkv")
            || lp.endsWith(".avi") || lp.endsWith(".mov")
    }

    function desktopWallpaperPath(monitorName = ""): string {
        return root.effectiveWallpaperPath
    }

    // Delegate to the Ryoku wallpaper IPC; the subshell itself never writes.
    function select(filePath, darkMode = false, monitorName = "", target = "") {
        const path = String(filePath ?? "").replace(/^file:\/\//, "")
        if (!path) return
        Quickshell.execDetached(["ryoku", "wallpaper", "set", path])
    }

    // ── Picker surface: neutral values so bindings don't break ──
    property var folderInfo: ({})
    readonly property string effectiveDirectory: ""
    readonly property string wallpapersHome: `${Directories.home}/Pictures/Wallpapers`
    property var folders: []
    property var wallpapers: []
    property var places: []
    property var folderPinned: ({})
    readonly property string internalPreviewPath: ""
    readonly property bool canGoBack: false
    readonly property bool canGoForward: false

    function scanFolders(): void {}
    function generateThumbnail(size: string): string { return "" }
    function previewWallpaper(path: string): void {}
    function cancelWallpaperPreview(): void {}
    function pickerDelayFor(path: string): int { return 0 }
    function currentSelectionTarget(): string { return "" }
    function isCurrentWallpaperPath(path: string): bool { return path === root.effectiveWallpaperPath }
    function checkPlaces(): void {}
    function setDirectory(dir: string): void {}
    function navigateBack(): void {}
    function navigateForward(): void {}
    function navigateUp(): void {}
    function randomFromCurrentFolder(): string { return "" }
    function togglePinnedFolder(path: string): void {}
}
