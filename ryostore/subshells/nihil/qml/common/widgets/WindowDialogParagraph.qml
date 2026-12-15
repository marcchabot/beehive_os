import QtQuick
import Quickshell
import common
import "../functions"
import "."

StyledText {
    text: "Some body content"
    color: Appearance.colors.colOnSurfaceVariant
    font.pixelSize: Appearance.font.pixelSize.small
    wrapMode: Text.Wrap
}
