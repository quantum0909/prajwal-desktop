import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.push-queue"

  property var queueItems: []
  property string lastRawJson: ""
  property bool isPushing: false
  property string statusMsg: "Ready"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  function reloadQueue() {
    if (!listProc.running) {
      listProc.running = true
    }
  }

  function pushRepo(repoPath, pushCmd) {
    if (pushProc.running) return
    root.isPushing = true
    root.statusMsg = "Pushing " + repoPath.split("/").pop() + "..."
    pushProc.command = [
      "__HOME__/.local/bin/omarchy-push-repo",
      "push",
      repoPath,
      pushCmd || "git push"
    ]
    pushProc.running = true
  }

  function removeRepo(repoPath) {
    if (removeProc.running) return
    removeProc.command = [
      "__HOME__/.local/bin/omarchy-push-repo",
      "remove",
      repoPath
    ]
    removeProc.running = true
  }

  Process {
    id: listProc
    command: ["__HOME__/.local/bin/omarchy-push-repo", "list"]
    stdout: StdioCollector {
      id: listOut
      waitForEnd: true
    }
    onExited: function(exitCode) {
      if (exitCode === 0) {
        try {
          var raw = listOut.text.trim() || "[]"
          if (raw !== root.lastRawJson) {
            var parsed = JSON.parse(raw)
            if (Array.isArray(parsed)) {
              root.lastRawJson = raw
              root.queueItems = parsed
            }
          }
        } catch (e) {}
      }
    }
  }

  Process {
    id: pushProc
    onExited: function(exitCode) {
      root.isPushing = false
      root.statusMsg = exitCode === 0 ? "Push succeeded!" : "Push failed (see notification)"
      root.reloadQueue()
    }
  }

  Process {
    id: removeProc
    onExited: function() {
      root.reloadQueue()
    }
  }

  Timer {
    id: pollTimer
    interval: 4000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: root.reloadQueue()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    fontFamily: "Font Awesome 7 Free Solid"
    text: "\uf093"
    active: true
    activeColor: Commons.Color.accent
    dimmed: false
    tooltipText: "Push Queue (" + root.queueItems.length + " queued)\nClick to open"

    onPressed: function() {
      root.reloadQueue()
      popupCard.open = !popupCard.open
    }
  }

  PopupCard {
    id: popupCard
    anchorItem: button
    bar: root.bar
    owner: root
    contentWidth: popupCard.fittedContentWidth(Style.space(320))
    contentHeight: popupCard.fittedContentHeight(contentCol.implicitHeight)
    triggerMode: "click"

    Column {
      id: contentCol
      anchors.fill: parent
      anchors.margins: Style.spacing.md
      spacing: Style.spacing.sm

      Row {
        width: parent.width
        spacing: Style.spacing.sm
        Text {
          textFormat: Text.PlainText
          text: "\uf093"
          color: Commons.Color.accent
          font.family: "Font Awesome 7 Free Solid"
          font.pixelSize: Style.font.display
        }
        Column {
          anchors.verticalCenter: parent.verticalCenter
          Text {
            textFormat: Text.PlainText
            text: "Repo Push Queue"
            color: Commons.Color.foreground
            font.bold: true
            font.pixelSize: Style.font.body
          }
          Text {
            textFormat: Text.PlainText
            text: root.queueItems.length + " folder(s) queued — " + root.statusMsg
            color: Qt.darker(Commons.Color.foreground, 1.3)
            font.pixelSize: Style.font.caption
          }
        }
      }

      Rectangle {
        width: parent.width
        height: 1
        color: Qt.alpha(Commons.Color.foreground, 0.15)
      }

      Text {
        visible: root.queueItems.length === 0
        textFormat: Text.PlainText
        text: "No folders queued."
        color: Qt.darker(Commons.Color.foreground, 1.4)
        font.pixelSize: Style.font.caption
      }

      Repeater {
        model: root.queueItems
        delegate: RowLayout {
          required property var modelData
          width: contentCol.width
          spacing: Style.spacing.xs

          ColumnLayout {
            Layout.fillWidth: true
            spacing: 1
            Text {
              Layout.fillWidth: true
              elide: Text.ElideRight
              textFormat: Text.PlainText
              text: modelData.name || modelData.path
              color: Commons.Color.foreground
              font.bold: true
              font.pixelSize: Style.font.caption
            }
            Text {
              Layout.fillWidth: true
              elide: Text.ElideMiddle
              textFormat: Text.PlainText
              text: modelData.path
              color: Qt.darker(Commons.Color.foreground, 1.45)
              font.pixelSize: Style.font.micro || 10
            }
          }

          Button {
            text: root.isPushing ? "..." : "Push"
            enabled: !root.isPushing
            width: Style.space(56)
            height: Style.space(26)
            selected: true
            onClicked: root.pushRepo(modelData.path, modelData.command)
          }

          Button {
            text: "✕"
            enabled: !root.isPushing
            width: Style.space(26)
            height: Style.space(26)
            onClicked: root.removeRepo(modelData.path)
          }
        }
      }
    }
  }
}
