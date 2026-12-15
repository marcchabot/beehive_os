//@ pragma UseQApplication
//@ pragma NativeTextRendering
//@ pragma ShellId nihil-test
//@ pragma AppId nihil-test
//@ pragma Env QS_NO_RELOAD_POPUP=1
//@ pragma Env QT_QUICK_CONTROLS_STYLE=Basic
//@ pragma Env QSG_RENDER_LOOP=threaded

import common
import nihil
import "./common/widgets"

import QtQuick
import Quickshell
import Quickshell.Io
import services
import "./services/deferred"

ShellRoot {
    id: root

    // Test entry: NiHiL family mounted directly (host-agnostic smoke).
    ShellNihilPanelsImpl {
        id: panels
    }
}
