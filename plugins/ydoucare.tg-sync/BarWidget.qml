import QtQuick
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.tg-sync"

  property bool isPreferredNet: true
  property bool isRunning: false
  property bool isOnline: false
  property int fileCount: 0
  property int unsyncedCount: 0

  readonly property color cloudColor: root.isRunning
    ? "#e1875c"
    : ((root.isOnline && root.isPreferredNet && root.unsyncedCount === 0) ? "#a9b665" : "#ea6962")

  implicitWidth: button.slotSize
  implicitHeight: button.slotSize

  Process {
    id: statusProc
    command: ["curl", "-sf", "--max-time", "2", "http://127.0.0.1:8766/api/status"]
    stdout: StdioCollector {
      id: statusOut
      waitForEnd: true
    }
    onExited: function(exitCode) {
      if (exitCode === 0) {
        try {
          var data = JSON.parse(statusOut.text.trim());
          root.isOnline = true;
          root.isPreferredNet = data.network_allowed !== false;
          root.isRunning = !!(data.progress && data.progress.active);
          root.fileCount = data.file_count || 0;
          root.unsyncedCount = data.total_unsynced_files || 0;
        } catch (e) {
          root.isOnline = false;
        }
      } else {
        root.isOnline = false;
        root.isRunning = false;
      }
    }
  }

  Timer {
    interval: 5000
    running: true
    repeat: true
    triggeredOnStart: true
    onTriggered: statusProc.running = true
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    iconComponent: Component {
      Text {
        text: root.isRunning ? "󰦗" : (root.isOnline && root.isPreferredNet ? "󰅟" : "󰅤")
        color: root.cloudColor
        font.pixelSize: button.iconSize
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
      }
    }
    tooltipText: !root.isOnline
      ? "Telegram Sync (stopped) — Left/Middle-click: open"
      : (root.isRunning
          ? ("Telegram Syncing... (" + root.fileCount + " files) — Left-click: pause | Middle-click: open")
          : (root.unsyncedCount > 0 || !root.isPreferredNet
              ? ("Telegram Sync: Not synced (" + root.unsyncedCount + " pending) — Left-click: sync | Middle-click: open")
              : ("Telegram Sync: Synced (" + root.fileCount + " files) — Left-click: sync | Middle-click: open")))
    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.MiddleButton || !root.isOnline) {
        Quickshell.execDetached(["__HOME__/.local/bin/telegram-sync", "--port", "8766", "--data-dir", "__HOME__/.local/share/telegram-sync"]);
        refreshSoon.restart();
        return;
      }
      if (root.isRunning) {
        Quickshell.execDetached(["curl", "-sf", "-X", "POST", "http://127.0.0.1:8766/api/sync/pause"]);
      } else {
        Quickshell.execDetached(["curl", "-sf", "-X", "POST", "-H", "Content-Type: application/json", "-d", "{}", "http://127.0.0.1:8766/api/sync"]);
      }
      refreshSoon.restart();
    }
  }

  Timer {
    id: refreshSoon
    interval: 900
    repeat: false
    onTriggered: statusProc.running = true
  }
}
