import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Panel {
  id: root
  moduleName: "ydoucare.wallpaper-control"
  ipcTarget: "ydoucare.wallpaper-control"

  property bool daemonRunning: false
  property int intervalSec: 60
  property int durationMs: 1000
  property string transitionType: "fade"

  readonly property string configPath: Quickshell.env("HOME") + "/.config/omarchy/wallpaper-cycler.json"

  FileView {
    id: configFile
    path: root.configPath
    watchChanges: true
    printErrors: false
    onLoaded: {
      try {
        var obj = JSON.parse(text())
        if (obj.interval_sec) root.intervalSec = obj.interval_sec
        if (obj.duration_ms) root.durationMs = obj.duration_ms
        if (obj.transition) root.transitionType = obj.transition
      } catch (e) {}
    }
    onFileChanged: reload()
  }

  function saveConfig(sec, dur, trans) {
    root.intervalSec = sec
    root.durationMs = dur
    root.transitionType = trans
    var json = JSON.stringify({
      "interval_sec": sec,
      "duration_ms": dur,
      "transition": trans
    }, null, 2)
    configFile.setText(json + "\n")
    if (root.bar) {
      root.bar.run("__HOME__/.local/bin/wallpaper-cycler reload")
    }
  }

  Process {
    id: statusProc
    command: ["__HOME__/.local/bin/wallpaper-cycler", "status"]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
    }
    onExited: function(code) {
      if (code === 0) {
        var str = (statusOut.text || "").trim()
        root.daemonRunning = str.indexOf("RUNNING") === 0
      }
    }
  }

  Timer {
    id: pollTimer
    interval: 2000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: {
      if (!statusProc.running) statusProc.running = true
    }
  }

  Process {
    id: startProc
    command: ["__HOME__/.local/bin/wallpaper-cycler", "start"]
  }

  Process {
    id: stopProc
    command: ["__HOME__/.local/bin/wallpaper-cycler", "stop"]
  }

  function toggleDaemon() {
    if (root.daemonRunning) {
      if (root.bar) root.bar.run("__HOME__/.local/bin/wallpaper-cycler stop")
      else stopProc.running = true
      root.daemonRunning = false
    } else {
      if (root.bar) root.bar.run("__HOME__/.local/bin/wallpaper-cycler start")
      else startProc.running = true
      root.daemonRunning = true
    }
    pollTimer.restart()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\uf03e" // FontAwesome photo/image icon (always renders crisply in all themes)
    active: root.daemonRunning
    tooltipText: "Wallpaper Cycler (" + (root.daemonRunning ? "Active: " + root.intervalSec + "s" : "Paused") + ")\nLeft-click: Pause / Resume (Free resources)\nRight-click: Settings UI"

    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.RightButton) {
        root.toggle()
      } else {
        root.toggleDaemon()
      }
    }
  }

  KeyboardPanel {
    id: popupPanel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    contentWidth: popupPanel.fittedContentWidth(Style.space(270))
    contentHeight: popupPanel.fittedContentHeight(settingsCol.implicitHeight)

    Column {
      id: settingsCol
      anchors.fill: parent
      anchors.margins: Style.spacing.md
      spacing: Style.spacing.sm

      Row {
        width: parent.width
        spacing: Style.spacing.sm
        Text {
          textFormat: Text.PlainText
          text: "\uf03e"
          color: Commons.Color.accent
          font.family: root.bar ? root.bar.fontFamily : Style.font.family
          font.pixelSize: Style.font.display
        }
        Column {
          anchors.verticalCenter: parent.verticalCenter
          Text {
            textFormat: Text.PlainText
            text: "Wallpaper Cycler"
            color: Commons.Color.foreground
            font.bold: true
            font.pixelSize: Style.font.body
          }
          Text {
            textFormat: Text.PlainText
            text: root.daemonRunning ? "Running (" + root.intervalSec + "s)" : "Stopped (Saving Resources)"
            color: root.daemonRunning ? Commons.Color.accent : Qt.darker(Commons.Color.foreground, 1.4)
            font.pixelSize: Style.font.caption
          }
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Qt.alpha(Commons.Color.foreground, 0.15)
      }

      // Interval Selection
      Text {
        textFormat: Text.PlainText
        text: "Change Interval:"
        color: Qt.darker(Commons.Color.foreground, 1.2)
        font.pixelSize: Style.font.caption
        font.bold: true
      }

      Row {
        spacing: Style.spacing.xs
        Repeater {
          model: [
            { label: "10s", val: 10 },
            { label: "30s", val: 30 },
            { label: "1m", val: 60 },
            { label: "5m", val: 300 }
          ]
          Button {
            required property var modelData
            text: modelData.label
            width: Style.space(52)
            height: Style.space(26)
            selected: root.intervalSec === modelData.val
            onClicked: {
              root.saveConfig(modelData.val, root.durationMs, root.transitionType)
            }
          }
        }
      }

      // Transition Duration
      Text {
        textFormat: Text.PlainText
        text: "Transition Speed:"
        color: Qt.darker(Commons.Color.foreground, 1.2)
        font.pixelSize: Style.font.caption
        font.bold: true
      }

      Row {
        spacing: Style.spacing.xs
        Repeater {
          model: [
            { label: "0.5s", val: 500 },
            { label: "1.0s", val: 1000 },
            { label: "2.0s", val: 2000 }
          ]
          Button {
            required property var modelData
            text: modelData.label
            width: Style.space(68)
            height: Style.space(26)
            selected: root.durationMs === modelData.val
            onClicked: {
              root.saveConfig(root.intervalSec, modelData.val, root.transitionType)
            }
          }
        }
      }

      // Transition Type
      Text {
        textFormat: Text.PlainText
        text: "Animation Style:"
        color: Qt.darker(Commons.Color.foreground, 1.2)
        font.pixelSize: Style.font.caption
        font.bold: true
      }

      Row {
        spacing: Style.spacing.xs
        Button {
          text: "Smooth Fade"
          width: Style.space(110)
          height: Style.space(26)
          selected: root.transitionType === "fade"
          onClicked: root.saveConfig(root.intervalSec, root.durationMs, "fade")
        }
        Button {
          text: "Wipe Mask"
          width: Style.space(110)
          height: Style.space(26)
          selected: root.transitionType === "wipe"
          onClicked: root.saveConfig(root.intervalSec, root.durationMs, "wipe")
        }
      }

      // Quick Next Button
      Button {
        width: parent.width
        height: Style.space(28)
        text: "Next Wallpaper Now"
        onClicked: {
          if (root.bar) root.bar.run("__HOME__/.local/bin/wallpaper-cycler next")
        }
      }
    }
  }
}
