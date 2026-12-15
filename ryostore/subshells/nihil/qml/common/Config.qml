pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Quickshell.Io
import "NihilConfigSchema.qml" as Schema

Singleton {
    id: root

    property string filePath: `${Directories.dataHome}/ryoku/subshells/nihil/config.json`
    property var options: ({})
    property bool ready: false
    property int revision: 0
    property int readWriteDelay: 50 // milliseconds
    property bool blockWrites: false
    signal configChanged

    property var _jsonMirror: ({})
    property var _undeclaredSaid: ({})
    property var _previewedKeys: ({})

    function _bumpRevision(): void {
        root.revision = (root.revision + 1) % 2147483647
    }

    function _isNihilKey(keys): bool {
        return keys.length > 0 && keys[0] === "nihil"
    }

    // A list handed over from QML is a sequence, not an Array: store plain JSON.
    function _plain(value: var): var {
        if (value === null || typeof value !== "object") return value
        if (Array.isArray(value)) return value.map(item => root._plain(item))
        if (typeof value.length === "number" && Object.getPrototypeOf(value) !== Object.prototype)
            return Array.from(value, item => root._plain(item))
        const out = {}
        for (const key of Object.keys(value)) out[key] = root._plain(value[key])
        return out
    }

    function _keysOf(nestedKey): var {
        if (Array.isArray(nestedKey)) return nestedKey
        if (typeof nestedKey === "string") return nestedKey.split(".")
        return []
    }

    function _convert(value: var): var {
        if (typeof value === "string") {
            const trimmed = value.trim()
            if (trimmed === "true" || trimmed === "false" || !isNaN(Number(trimmed))) {
                try { return JSON.parse(trimmed) } catch (e) { return value }
            }
        }
        return value
    }

    function _undeclared(keys, at, quiet): bool {
        const path = keys.join(".")
        if (!quiet && !root._undeclaredSaid[path]) {
            root._undeclaredSaid[path] = true
            console.warn("[NihilConfig] " + path + ": not a nihil.* path, write dropped (read-only default)")
        }
        return false
    }

    function _applyNestedKey(nestedKey, value, quiet) {
        const keys = root._keysOf(nestedKey)
        if (keys.length === 0) {
            console.warn("[NihilConfig] setNestedValue called with empty key")
            return false
        }
        if (!root._isNihilKey(keys))
            return root._undeclared(keys, keys.length - 1, quiet)
        const convertedValue = root._convert(value)
        let obj = root.options
        for (let i = 0; i < keys.length - 1; ++i) {
            if (!obj[keys[i]] || typeof obj[keys[i]] !== "object" || Array.isArray(obj[keys[i]]))
                obj[keys[i]] = {}
            obj = obj[keys[i]]
        }
        const lastKey = keys[keys.length - 1]
        obj[lastKey] = convertedValue
        return true
    }

    function _applyToMirror(nestedKey, value): void {
        const keys = root._keysOf(nestedKey)
        if (keys.length === 0) return
        let obj = root._jsonMirror
        for (let i = 0; i < keys.length - 1; i++) {
            if (!obj[keys[i]] || typeof obj[keys[i]] !== "object" || Array.isArray(obj[keys[i]]))
                obj[keys[i]] = {}
            obj = obj[keys[i]]
        }
        obj[keys[keys.length - 1]] = value
    }

    function _alreadyHolds(nestedKey, value): bool {
        if (value !== null && typeof value === "object") return false
        const path = Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "")
        if (!path || root._previewedKeys[path]) return false
        const now = root.getNestedValue(nestedKey, undefined)
        return now !== undefined && (typeof now !== "object" || now === null) && now === value
    }

    function getNestedValue(nestedKey, fallback) {
        const keys = root._keysOf(nestedKey)
        if (keys.length === 0) return fallback
        let obj = root.options
        for (let i = 0; i < keys.length; ++i) {
            if (obj === undefined || obj === null) return fallback
            void root.revision
            obj = obj[keys[i]]
        }
        void root.revision
        return (obj === undefined || obj === null) ? fallback : obj
    }

    function setNestedValue(nestedKey, value) {
        value = root._plain(value)
        if (root._alreadyHolds(nestedKey, value)) return
        delete root._previewedKeys[Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "")]
        if (root._applyNestedKey(nestedKey, value) === false) return
        root._applyToMirror(nestedKey, value)
        fileWriteTimer.restart()
        root._bumpRevision()
        root.configChanged()
    }

    function previewNestedValue(nestedKey, value) {
        root._previewedKeys[Array.isArray(nestedKey) ? nestedKey.join(".") : String(nestedKey ?? "")] = true
        root._applyNestedKey(nestedKey, root._plain(value), true)
    }

    function setNestedValues(updates) {
        if (!updates || typeof updates !== "object") return
        updates = root._plain(updates)
        const paths = Object.keys(updates).filter(path => !root._alreadyHolds(path, updates[path]))
        for (let i = 0; i < paths.length; ++i) {
            delete root._previewedKeys[paths[i]]
            if (root._applyNestedKey(paths[i], updates[paths[i]]) === false) continue
            root._applyToMirror(paths[i], updates[paths[i]])
        }
        if (paths.length > 0) {
            fileWriteTimer.restart()
            root._bumpRevision()
            root.configChanged()
        }
    }

    function flushWrites(): void {
        fileWriteTimer.stop()
        if (root.ready)
            configFileView.setText(JSON.stringify(root._jsonMirror, null, 2) + "\n")
    }

    function flushWritesAndWait(): void {
        root.flushWrites()
        configFileView.waitForJob?.()
    }

    function _deepMerge(target, source): var {
        for (const k of Object.keys(source)) {
            const v = source[k]
            if (v !== null && typeof v === "object" && !Array.isArray(v)
                && target[k] !== null && typeof target[k] === "object" && !Array.isArray(target[k]))
                root._deepMerge(target[k], v)
            else
                target[k] = root._plain(v)
        }
        return target
    }

    Timer {
        id: fileWriteTimer
        interval: root.readWriteDelay
        repeat: false
        onTriggered: {
            if (!root.ready) return
            configFileView.setText(JSON.stringify(root._jsonMirror, null, 2) + "\n")
        }
    }

    FileView {
        id: configFileView
        path: root.filePath
        watchChanges: true
        blockWrites: root.blockWrites
        onLoaded: {
            let disk = {}
            try { disk = JSON.parse(configFileView.text() || "{}") } catch (e) { disk = {} }
            root._jsonMirror = disk
            // Serve embedded defaults for every namespace the file doesn't cover.
            root.options = root._deepMerge(root._plain(Schema.NihilConfigSchema.defaults), disk)
            root._bumpRevision()
            root.ready = true
            root.configChanged()
        }
        onLoadFailed: error => {
            if (error == FileViewError.FileNotFound) {
                const parentDir = root.filePath.substring(0, root.filePath.lastIndexOf("/"))
                Quickshell.execDetached(["mkdir", "-p", parentDir])
                root._jsonMirror = {}
                root.options = root._plain(Schema.NihilConfigSchema.defaults)
                fileWriteTimer.restart()
            }
            root.ready = true
        }
    }
}
