pragma ComponentBehavior: Bound
import services
import common
import common.widgets
import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Bluetooth
import shared.overlay.crosshair
import shared.overlay.volumeMixer
import shared.overlay.floatingImage
import shared.overlay.fpsLimiter
import shared.overlay.recorder
import shared.overlay.resources
import shared.overlay.gamePerformance
import shared.overlay.notes
import shared.overlay.discord
import shared.overlay.notifications
import shared.overlay.clock
import shared.overlay.timer
import shared.overlay.network

DelegateChooser {
    id: root
    role: "identifier"

    DelegateChoice { roleValue: "crosshair"; Crosshair {} }
    DelegateChoice { roleValue: "floatingImage"; FloatingImage {} }
    DelegateChoice { roleValue: "fpsLimiter"; FpsLimiter {} }
    DelegateChoice { roleValue: "recorder"; Recorder {} }
    DelegateChoice { roleValue: "resources"; Resources {} }
    DelegateChoice { roleValue: "gamePerformance"; GamePerformance {} }
    DelegateChoice { roleValue: "notes"; Notes {} }
    DelegateChoice { roleValue: "discord"; Discord {} }
    DelegateChoice { roleValue: "volumeMixer"; VolumeMixer {} }
    DelegateChoice { roleValue: "notifications"; Notifications {} }
    DelegateChoice { roleValue: "clock"; Clock {} }
    DelegateChoice { roleValue: "timer"; TimerTool {} }
    DelegateChoice { roleValue: "network"; Network {} }
}
