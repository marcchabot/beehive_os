pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
    id: root

    // No Ryoku weather service wired in the subshell: offline no-data fallback.
    readonly property bool enabled: false
    property var data: ({})
    readonly property string visibleCity: ""
    readonly property bool showVisibleCity: false
    readonly property bool stale: true
    readonly property string updatedLabel: "—"

    function isNightNow(): bool {
        const h = new Date().getHours()
        return h < 6 || h >= 18
    }

    function describeWeather(code, night): string {
        const descriptions = {
            "113": night === true ? "Clear" : "Sunny",
            "116": "Partly cloudy",
            "119": "Cloudy",
            "122": "Overcast",
            "143": "Mist",
            "176": "Light rain",
            "179": "Light sleet",
            "182": "Light sleet",
            "185": "Light sleet",
            "200": "Thunderstorm",
            "227": "Snow",
            "230": "Snow",
            "248": "Fog",
            "260": "Fog",
            "263": "Light rain",
            "266": "Light rain",
            "281": "Sleet",
            "284": "Sleet",
            "293": "Light rain",
            "296": "Light rain",
            "299": "Rain",
            "302": "Heavy rain",
            "305": "Rain",
            "308": "Heavy rain",
            "311": "Freezing rain",
            "314": "Freezing rain",
            "317": "Sleet",
            "320": "Snow",
            "323": "Snow",
            "326": "Snow",
            "329": "Snow",
            "332": "Snow",
            "335": "Heavy snow",
            "338": "Heavy snow",
            "350": "Rain",
            "353": "Light rain",
            "356": "Rain",
            "359": "Heavy rain",
            "362": "Sleet",
            "365": "Sleet",
            "368": "Snow",
            "371": "Snow",
            "374": "Rain",
            "377": "Rain",
            "386": "Thunderstorm",
            "389": "Thunderstorm",
            "392": "Thunderstorm",
            "395": "Snow"
        }
        return descriptions[String(code ?? "113")] ?? "Sunny"
    }

    // WMO code -> wttr-style code, same table as the iNiR service.
    function _wmoToWttr(code): string {
        const m = {
            0: "113", 1: "116", 2: "116", 3: "122",
            45: "143", 48: "248",
            51: "263", 53: "266", 55: "281", 56: "281", 57: "284",
            61: "293", 63: "299", 65: "302", 66: "311", 67: "314",
            71: "323", 73: "329", 75: "335", 77: "368",
            80: "353", 81: "356", 82: "359", 85: "368", 86: "371",
            95: "200", 96: "386", 99: "392"
        }
        return m[parseInt(code)] ?? "113"
    }
}
