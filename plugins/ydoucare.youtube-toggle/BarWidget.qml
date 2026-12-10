import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.youtube-toggle"

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: launchProc
    command: ["__HOME__/.local/bin/yt-toggle"]
  }

  function launch() {
    if (root.bar && root.bar.run) {
      root.bar.run("__HOME__/.local/bin/yt-toggle")
    } else {
      launchProc.running = true
    }
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    tooltipText: "YouTube\nClick to open"

    iconComponent: Component {
      Item {
        width: button.opticalSize
        height: button.opticalSize

        Image {
          anchors.centerIn: parent
          width: button.opticalSize
          height: button.opticalSize
          source: Qt.resolvedUrl("youtube.svg")
          sourceSize.width: button.opticalSize * 2
          sourceSize.height: button.opticalSize * 2
          fillMode: Image.PreserveAspectFit
          smooth: true
          mipmap: true
          opacity: button.tooltipHovered ? 1.0 : 0.85

          Behavior on opacity {
            NumberAnimation { duration: 150; easing.type: Easing.OutCubic }
          }
        }
      }
    }

    onPressed: function() {
      root.launch()
    }
  }
}
