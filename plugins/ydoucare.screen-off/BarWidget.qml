import QtQuick
import Quickshell
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.screen-off"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰶐"
    tooltipText: "Turn Off Screen (Wakes on Escape or Enter only; mouse wiggle ignored)"
    onPressed: function(b) {
      Quickshell.execDetached(["__HOME__/.local/bin/screen-off"])
    }
  }
}
