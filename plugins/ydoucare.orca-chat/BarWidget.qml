import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.orca-chat"

  // Check running state directly from Hyprland window list (reactive & instant)
  // plus fallback to process check
  property bool procRunning: false

  readonly property bool isOrcaRunning: {
    if (procRunning) return true

    var list = Hyprland.toplevels.values
    for (var i = 0; i < list.length; i++) {
      var item = list[i]
      var cls = (item.initialClass || item.class || "").toLowerCase()
      var title = (item.title || "").toLowerCase()
      var appId = (item.wayland && item.wayland.appId ? item.wayland.appId : "").toLowerCase()
      if (cls.indexOf("orca") !== -1 || title.indexOf("orcaslicer") !== -1 || appId.indexOf("orca") !== -1) {
        return true
      }
    }
    return false
  }

  visible: isOrcaRunning
  implicitWidth: isOrcaRunning ? button.slotSize : 0
  implicitHeight: isOrcaRunning ? button.slotSize : 0

  Behavior on implicitWidth {
    NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
  }

  // Backup fallback poller for any non-windowed/background orca processes
  Process {
    id: checkProc
    command: ["pgrep", "-i", "orca"]
    stdout: StdioCollector {
      id: pgrepOut
      waitForEnd: true
    }
    onExited: function(exitCode) {
      root.procRunning = (exitCode === 0 && (pgrepOut.text || "").trim().length > 0)
    }
  }

  Timer {
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!checkProc.running) {
        checkProc.running = true
      }
    }
  }

  Process {
    id: launchProc
    command: ["__HOME__/.local/bin/orca-chat-toggle"]
  }

  Process {
    id: killProc
    command: ["pkill", "-9", "-f", "orca"]
    onExited: {
      root.procRunning = false
      if (!checkProc.running) checkProc.running = true
    }
  }

  function launch() {
    if (root.bar && root.bar.run) {
      root.bar.run("__HOME__/.local/bin/orca-chat-toggle")
    } else {
      launchProc.running = true
    }
  }

  function killOrca() {
    if (root.bar && root.bar.run) {
      root.bar.run("pkill -9 -f orca")
    } else {
      killProc.running = true
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    tooltipText: "OrcaSlicer Assistant\n• Left click: Open diagnostic chat\n• Middle click: Kill OrcaSlicer"

    iconComponent: Component {
      Image {
        anchors.fill: parent
        source: Qt.resolvedUrl("orca.png")
        sourceSize.width: button.opticalSize
        sourceSize.height: button.opticalSize
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
        opacity: button.tooltipHovered ? 1.0 : 0.85

        Behavior on opacity {
          NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
        }
      }
    }

    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.MiddleButton) {
        root.killOrca()
      } else {
        root.launch()
      }
    }
  }
}
