import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.mathfix"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: proc
    command: ["__HOME__/.local/bin/obsidian-mathfix"]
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
    text: "\uf1ec"
    tooltipText: "Fix Math Delimiters in Obsidian Vaults"
    onPressed: function(b) {
      spinAnim.restart()
      if (root.bar) {
        root.bar.run("__HOME__/.local/bin/obsidian-mathfix")
      } else {
        if (!proc.running) proc.running = true
      }
    }
  }
}
