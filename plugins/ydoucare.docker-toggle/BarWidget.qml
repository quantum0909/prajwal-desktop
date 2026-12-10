import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.docker-toggle"

  property string dockerState: "STOPPED"
  property int containerCount: 0

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: statusProc
    command: ["__HOME__/.local/bin/docker-toggle", "status"]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
    }
    onExited: function(exitCode) {
      if (exitCode === 0) {
        var out = (statusOut.text || "").trim()
        var parts = out.split(":")
        if (parts.length >= 2) {
          root.dockerState = parts[0]
          root.containerCount = parseInt(parts[1], 10) || 0
        }
      }
    }
  }

  Process {
    id: actionProc
    command: []
    onExited: {
      refreshTimer.restart()
    }
  }

  Timer {
    id: refreshTimer
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!statusProc.running) {
        statusProc.running = true
      }
    }
  }

  function runAction(arg) {
    if (root.bar) {
      root.bar.run("__HOME__/.local/bin/docker-toggle " + arg)
    } else {
      actionProc.command = ["__HOME__/.local/bin/docker-toggle", arg]
      actionProc.running = true
    }
    refreshTimer.restart()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    fontFamily: "Font Awesome 7 Brands"
    text: "\uf308"
    active: root.dockerState === "PAUSED"
    activeColor: bar ? bar.urgent : Color.urgent
    dimmed: root.dockerState === "STOPPED" || root.dockerState === "EMPTY"
    tooltipText: {
      if (root.dockerState === "PAUSED") {
        return "Docker: Paused (" + root.containerCount + ")\nClick: Resume\nRight-Click: Stop"
      } else if (root.dockerState === "RUNNING") {
        return "Docker: Running (" + root.containerCount + ")\nClick: Pause\nRight-Click: Stop"
      } else if (root.dockerState === "STOPPED") {
        return "Docker: Stopped (" + root.containerCount + ")\nRight-Click: Start"
      } else {
        return "Docker: No Containers"
      }
    }
    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.RightButton) {
        root.runAction("toggle-stop")
      } else {
        root.runAction("toggle-pause")
      }
    }
  }
}
