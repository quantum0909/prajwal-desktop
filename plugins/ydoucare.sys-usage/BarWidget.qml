import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.sys-usage"

  property int cpuVal: 0
  property var coreList: []
  property string ramGb: "0.00"
  property int ramPct: 0
  property int gpuVal: 0
  property int gpuMhz: 0
  property int diskVal: 0
  property string netSpeed: "0b"

  readonly property string fontFamily: root.bar ? root.bar.fontFamily : "monospace"

  function get10Color(pct) {
    var p = Math.max(0, Math.min(100, Math.round(pct)));
    if (p < 10) return "#3BCA6D"; // Medium Sea Green
    if (p < 20) return "#4FB867";
    if (p < 30) return "#63A662";
    if (p < 40) return "#77945C"; // Ivy
    if (p < 50) return "#8B8256";
    if (p < 60) return "#9E7150";
    if (p < 70) return "#B25F4A"; // Matrix
    if (p < 80) return "#C64D44";
    if (p < 90) return "#D93B3E";
    return "#ED2938";             // Red (#ED2938)
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Process {
    id: monitorProc
    command: ["__HOME__/.local/bin/sys-stat"]
    running: true
    stdout: SplitParser {
      onRead: function(line) {
        var str = String(line).trim();
        if (str.length === 0) return;
        try {
          var data = JSON.parse(str);
          if (data.c !== undefined) root.cpuVal = data.c;
          if (data.cores !== undefined) root.coreList = data.cores;
          if (data.r !== undefined) root.ramGb = data.r;
          if (data.rp !== undefined) root.ramPct = data.rp;
          if (data.d !== undefined) root.diskVal = data.d;
          if (data.g !== undefined) root.gpuVal = data.g;
          if (data.gm !== undefined) root.gpuMhz = data.gm;
          if (data.n !== undefined) root.netSpeed = data.n;
        } catch (e) {}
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
      if (!monitorProc.running) {
        monitorProc.running = true;
      }
    }
  }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: root.vertical ? -1 : Style.space(190)
    horizontalMargin: 4.0
    verticalPadding: 6.0
    tooltipText: {
      var txt = "System Telemetry:\n";
      txt += "CPU (Avg All Cores): " + root.cpuVal + "%\n";
      if (root.coreList && root.coreList.length > 0) {
        var half = Math.ceil(root.coreList.length / 2);
        var r1 = "  [";
        for (var i = 0; i < half; ++i) {
          r1 += "c" + i + ":" + root.coreList[i] + "%" + (i < half - 1 ? " " : "");
        }
        r1 += "]\n";
        var r2 = "  [";
        for (var j = half; j < root.coreList.length; ++j) {
          r2 += "c" + j + ":" + root.coreList[j] + "%" + (j < root.coreList.length - 1 ? " " : "");
        }
        r2 += "]\n";
        txt += r1 + r2;
      }
      txt += "RAM: " + root.ramGb + " GB (" + root.ramPct + "%)\n";
      txt += "Disk: " + root.diskVal + "%\n";
      txt += "GPU (All Cores/EUs): " + root.gpuVal + "%" + (root.gpuMhz > 0 ? " @ " + root.gpuMhz + "MHz" : "") + "\n";
      txt += "Network: " + root.netSpeed + "\n";
      txt += "Left-Click: Open / Focus btop\nRight-Click: Close btop";
      return txt;
    }

    onPressed: function(mouseBtn) {
      if (root.bar) {
        if (mouseBtn === Qt.RightButton) {
          root.bar.run("__HOME__/.local/bin/btop-toggle close");
        } else {
          root.bar.run("__HOME__/.local/bin/btop-toggle open");
        }
      }
    }

    Row {
      id: statRow
      anchors.centerIn: parent
      spacing: Style.space(4)

      Item {
        width: Style.space(38)
        height: button.height

        Text {
          anchors.centerIn: parent
          text: "c:" + root.cpuVal
          color: root.get10Color(root.cpuVal)
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          renderType: Text.NativeRendering
        }
      }

      Item {
        width: Style.space(52)
        height: button.height

        Text {
          anchors.centerIn: parent
          text: "r:" + root.ramGb
          color: root.get10Color(root.ramPct)
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          renderType: Text.NativeRendering
        }
      }

      Item {
        width: Style.space(38)
        height: button.height

        Text {
          anchors.centerIn: parent
          text: "d:" + root.diskVal
          color: root.get10Color(root.diskVal)
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          renderType: Text.NativeRendering
        }
      }

      Item {
        width: Style.space(38)
        height: button.height

        Text {
          anchors.centerIn: parent
          text: "g:" + root.gpuVal
          color: root.get10Color(root.gpuVal)
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          renderType: Text.NativeRendering
        }
      }
    }
  }
}
