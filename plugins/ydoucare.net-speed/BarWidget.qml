import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.net-speed"

  property string speed: "0b"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: netProc
    command: ["__HOME__/.local/bin/sys-stat", "--net"]
    running: true
    stdout: SplitParser {
      onRead: function(line) {
        var str = String(line).trim();
        if (str.length > 0) {
          root.speed = str;
        }
      }
    }
    onExited: function() {
      restartTimer.restart();
    }
  }

  Timer {
    id: restartTimer
    interval: 1000
    repeat: false
    onTriggered: {
      if (!netProc.running) {
        netProc.running = true;
      }
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.speed
    labelVisible: !root.vertical
    hasVisualContent: root.speed !== ""
    fixedWidth: root.vertical ? -1 : Style.space(38)
    horizontalMargin: 2.0
    verticalPadding: 6.0
    tooltipText: "Internet Throughput: " + root.speed
  }
}
