import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.ytmusic-toggle"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: toggleProc
    command: ["__HOME__/.local/bin/ytm-toggle"]
  }

  Process {
    id: exitProc
    command: ["__HOME__/.local/bin/ytm-close"]
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    tooltipText: "YouTube Music\nLeft-click: Open / Toggle Window (SUPER+M)\nRight-click: Turn Off & Free RAM"

    iconComponent: Component {
      Item {
        width: button.opticalSize
        height: button.opticalSize

        Image {
          anchors.centerIn: parent
          width: button.opticalSize
          height: button.opticalSize
          source: Qt.resolvedUrl("ytmusic.svg")
          sourceSize.width: button.opticalSize * 2
          sourceSize.height: button.opticalSize * 2
          fillMode: Image.PreserveAspectFit
          smooth: true
          mipmap: true
          opacity: button.tooltipHovered ? 0.90 : 0.70

          Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
          }
        }
      }
    }

    onPressed: function(b) {
      if (b === Qt.RightButton) {
        if (root.bar) {
          root.bar.run("__HOME__/.local/bin/ytm-close")
        } else {
          exitProc.running = true
        }
      } else {
        if (root.bar) {
          root.bar.run("__HOME__/.local/bin/ytm-toggle")
        } else {
          toggleProc.running = true
        }
      }
    }
  }
}
