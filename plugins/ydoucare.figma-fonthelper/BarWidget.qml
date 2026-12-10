import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.figma-fonthelper"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: proc
    command: ["__HOME__/.local/bin/figma-fonthelper"]
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    fontFamily: "Font Awesome 7 Brands"
    text: "\uf699"
    tooltipText: "Figma Font Helper"
    onPressed: function(b) {
      if (root.bar) {
        root.bar.run("__HOME__/.local/bin/figma-fonthelper")
      } else {
        proc.running = true
      }
    }
  }
}
