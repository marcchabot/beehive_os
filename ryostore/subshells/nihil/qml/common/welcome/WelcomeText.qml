import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import "../../services"
import "../../common"
import "../../common/widgets"
import "../../common/functions"
StyledText {
    readonly property var root: WelcomeHost.wizard
    defaultFont: root.welcomeFontMain
    color: root.welcomeOnSurface
    font.letterSpacing: 0
    font.variableAxes: ({})
}
