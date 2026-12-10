import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.apps-refresh"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: proc
    command: ["__HOME__/.local/bin/omarchy-sync-appimages"]
  }

  NumberAnimation {
    id: spinAnim
    target: button
    property: "textRotation"
    from: 0
    to: 360
    duration: 650
    easing.type: Easing.InOutQuad
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "\uf021"
    tooltipText: "Refresh Apps (Move from Downloads & Sync)"
    onPressed: function(b) {
      spinAnim.restart()
      if (root.bar) {
        root.bar.run("__HOME__/.local/bin/omarchy-sync-appimages")
      } else {
        if (!proc.running) proc.running = true
      }
    }
  }
}
