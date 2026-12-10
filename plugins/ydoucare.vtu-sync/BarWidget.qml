import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.vtu-sync"

  // ── Connection & Sync State ─────────────────────────────────────────────────
  property bool isPluggedIn: false
  property bool isStorageReady: false
  property string statusCode: "NOT_PLUGGED_SYNCED"
  property string statusText: "Not plugged in"
  property bool isSynced: true
  property int pendingCount: 0
  property var pendingFiles: []
  property int trackedCount: 156
  property string currentStatusMsg: "Ready"

  // ── Liquid Animation Variables ──────────────────────────────────────────────
  property real fillProgress: 0.0
  property real displayProgress: 0.0
  property bool isSyncing: false
  property bool isFinished: false
  property bool isError: false
  property real wavePhase: 0.0
  property real spinAngle: 0.0

  implicitWidth: Style.bar.iconSlot
  implicitHeight: Style.bar.iconSlot

  // Smooth animation for liquid rising
  Behavior on displayProgress {
    NumberAnimation {
      duration: 350
      easing.type: Easing.OutCubic
    }
  }

  // ── Sync Execution Process ──────────────────────────────────────────────────
  Process {
    id: syncProc
    command: ["__HOME__/vtu/.vtu-sync/vtu-phone-sync", "run"]
    stdout: SplitParser {
      onRead: function(line) {
        var str = String(line).trim();
        if (str.length === 0) return;

        if (str.indexOf("PROGRESS:") === 0) {
          var parts = str.substring(9).split(":");
          if (parts[0] === "DONE") {
            var count = parseInt(parts[1], 10) || 0;
            root.currentStatusMsg = "Synced " + count + " file" + (count === 1 ? "" : "s") + "!";
            root.finishSync(true);
          } else if (parts[0] === "ERROR") {
            root.currentStatusMsg = parts.slice(1).join(":");
            root.finishSync(false);
          } else if (parts.length >= 3) {
            var pct = parseFloat(parts[2]) || 0.0;
            var curTarget = Math.max(0.12, Math.min(1.0, pct / 100.0));
            root.fillProgress = curTarget;
            root.displayProgress = curTarget;
            if (parts.length >= 4) {
              root.currentStatusMsg = "Syncing (" + parts[0] + "): " + parts[3];
            }
          }
        } else if (str.indexOf("Scan complete:") !== -1) {
          root.currentStatusMsg = str;
        } else if (str.indexOf("Already up to date") !== -1) {
          root.currentStatusMsg = "All files up to date!";
          root.finishSync(true);
        }
      }
    }
    stderr: SplitParser {
      onRead: function(line) {
        var str = String(line).trim();
        if (str.length > 0) {
          root.currentStatusMsg = str;
        }
      }
    }
    onExited: function(exitCode) {
      if (exitCode === 0) {
        root.finishSync(true);
      } else {
        root.finishSync(false);
      }
      checkTimer.restart();
    }
  }

  // ── Fast Non-blocking Status Check Process ──────────────────────────────────
  Process {
    id: checkProc
    command: ["__HOME__/vtu/.vtu-sync/vtu-phone-sync", "json-status"]
    stdout: StdioCollector {
      id: checkOut
      waitForEnd: true
    }
    onExited: function(exitCode) {
      if (exitCode === 0) {
        try {
          var data = JSON.parse(checkOut.text.trim());
          root.isPluggedIn = !!data.usb_plugged;
          root.isStorageReady = !!data.storage_ready;
          root.statusCode = data.status_code || (data.storage_ready ? "PLUGGED_SYNCED" : "NOT_PLUGGED_SYNCED");
          root.statusText = data.status_text || "";
          root.isSynced = !!data.synced;
          root.pendingCount = data.pending || 0;
          root.pendingFiles = data.pending_files || [];
          if (data.tracked !== undefined) root.trackedCount = data.tracked;
          canvas.requestPaint();
        } catch (e) {}
      }
    }
  }

  Timer {
    id: checkTimer
    interval: 15000
    repeat: true
    running: !syncProc.running
    triggeredOnStart: true
    onTriggered: {
      if (!syncProc.running && !checkProc.running) {
        checkProc.running = true;
      }
    }
  }

  // ── Liquid Wave Animation Timer ─────────────────────────────────────────────
  Timer {
    id: waveTimer
    interval: 30
    repeat: true
    running: root.isSyncing
    onTriggered: {
      root.wavePhase = (root.wavePhase + 0.35) % (Math.PI * 2);
      root.spinAngle = (root.spinAngle + 12) % 360;
      canvas.requestPaint();
    }
  }

  // ── Completion Reset Timer ──────────────────────────────────────────────────
  Timer {
    id: resetTimer
    interval: 3800
    repeat: false
    onTriggered: {
      root.isFinished = false;
      root.isError = false;
      root.fillProgress = 0.0;
      root.displayProgress = 0.0;
      root.currentStatusMsg = "Ready";
      if (!checkProc.running) checkProc.running = true;
      canvas.requestPaint();
    }
  }

  // ── Preview Demo Animation Timer ────────────────────────────────────────────
  property int demoStep: 0
  Timer {
    id: demoTimer
    interval: 350
    repeat: true
    onTriggered: {
      root.demoStep += 1;
      if (root.demoStep === 1) {
        root.fillProgress = 0.30;
        root.displayProgress = 0.30;
      } else if (root.demoStep === 2) {
        root.fillProgress = 0.65;
        root.displayProgress = 0.65;
      } else if (root.demoStep === 3) {
        root.fillProgress = 0.95;
        root.displayProgress = 0.95;
      } else if (root.demoStep >= 4) {
        demoTimer.stop();
        root.currentStatusMsg = "Demo: Notes & books synced!";
        root.finishSync(true);
      }
    }
  }

  function previewAnimation() {
    if (root.isSyncing) return;
    resetTimer.stop();
    root.isFinished = false;
    root.isError = false;
    root.demoStep = 0;
    root.fillProgress = 0.1;
    root.displayProgress = 0.1;
    root.isSyncing = true;
    root.currentStatusMsg = "Preview: Syncing notes & books...";
    demoTimer.restart();
  }

  // ── Manual Sync Action ──────────────────────────────────────────────────────
  function triggerManualSync() {
    if (root.isSyncing) return;

    if (!root.isPluggedIn) {
      root.isError = true;
      root.currentStatusMsg = "Not plugged in — connect USB cable";
      resetTimer.restart();
      canvas.requestPaint();
      return;
    }

    resetTimer.stop();
    root.isFinished = false;
    root.isError = false;
    root.fillProgress = 0.08;
    root.displayProgress = 0.08;
    root.isSyncing = true;
    root.currentStatusMsg = root.isStorageReady ? "Scanning VTU folder..." : "Connecting to phone...";
    canvas.requestPaint();

    syncProc.running = true;
  }

  function finishSync(success) {
    root.isSyncing = false;
    if (success) {
      root.isFinished = true;
      root.isError = false;
      root.fillProgress = 1.0;
      root.displayProgress = 1.0;
      root.isSynced = true;
      root.pendingCount = 0;
    } else {
      root.isFinished = false;
      root.isError = true;
      root.fillProgress = 0.0;
      root.displayProgress = 0.0;
    }
    canvas.requestPaint();
    resetTimer.restart();
  }

  onDisplayProgressChanged: {
    canvas.requestPaint();
  }

  // ── Bar Button Component ────────────────────────────────────────────────────
  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    labelVisible: false
    hasVisualContent: true
    fixedWidth: root.vertical ? -1 : Style.bar.iconSlot
    fixedHeight: root.vertical ? Style.bar.iconSlot : -1

    tooltipText: {
      if (root.isSyncing) {
        return "Syncing...\n" + root.currentStatusMsg;
      }
      if (root.isFinished) {
        return "Plugged in & Synced\nAll changes up to date.";
      }
      if (root.isError) {
        var prefix = root.isPluggedIn ? "Plugged in (Action Required)\n" : "Not plugged in\n";
        return prefix + (root.currentStatusMsg || "Check connection.");
      }
      if (root.statusCode === "PLUGGED_CHARGING") {
        return "Plugged in (Charging only)\n" +
               "Phone is connected. To sync, select 'File Transfer' on your phone.\n\n" +
               "Right-Click: Open VTU folder";
      }
      if (root.statusCode === "PLUGGED_SYNCED") {
        return "Plugged in & Synced\n" +
               "All " + root.trackedCount + " files and notes are in sync.\n\n" +
               "Left-Click: Run sync check\n" +
               "Right-Click: Open VTU folder";
      }
      if (root.statusCode === "PLUGGED_READY") {
        var t1 = "Plugged in & Ready to sync\n" +
                 root.pendingCount + " change(s) waiting to sync:";
        for (var i = 0; i < root.pendingFiles.length; i++) {
          t1 += "\n  • " + root.pendingFiles[i];
        }
        t1 += "\n\nLeft-Click: Sync Now\nRight-Click: Open VTU folder";
        return t1;
      }
      if (root.statusCode === "NOT_PLUGGED_UNSYNCED") {
        var t2 = "Not plugged in & Not synced\n" +
                 root.pendingCount + " unsynced change(s):";
        for (var j = 0; j < root.pendingFiles.length; j++) {
          t2 += "\n  • " + root.pendingFiles[j];
        }
        t2 += "\n\nPlug in USB & select 'File Transfer' to sync.\nRight-Click: Open VTU folder";
        return t2;
      }
      // NOT_PLUGGED_SYNCED
      return "Not plugged in\n" +
             "All notes are synced.\n\n" +
             "Right-Click: Open VTU folder\n" +
             "Middle-Click: Preview animation";
    }

    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.RightButton) {
        if (root.bar) {
          root.bar.run("xdg-open __HOME__/vtu");
        } else {
          openFolderProc.running = true;
        }
      } else if (mouseBtn === Qt.MiddleButton) {
        root.previewAnimation();
      } else {
        root.triggerManualSync();
      }
    }

    Process {
      id: openFolderProc
      command: ["xdg-open", "__HOME__/vtu"]
    }

    // ── Visual Icon Container ─────────────────────────────────────────────────
    Item {
      id: visualSlot
      anchors.centerIn: parent
      width: 20
      height: 20

      // ── Liquid & Arc Canvas ─────────────────────────────────────────────────
      Canvas {
        id: canvas
        anchors.fill: parent
        renderStrategy: Canvas.Cooperative

        onPaint: {
          var ctx = getContext("2d");
          ctx.reset();

          var w = width;
          var h = height;
          var cx = w / 2;
          var cy = h / 2;
          var r = Math.min(w, h) / 2 - 1.0;
          if (r <= 0) return;

          var fg = root.bar ? root.bar.barForeground : Color.foreground;
          var defaultTrack = Qt.rgba(fg.r, fg.g, fg.b, 0.22);
          var syncCol = "#0ea5e9";     // Sky blue
          var liquidCol = "#0284c7";   // Deep liquid blue
          var successCol = "#10b981";  // Emerald green
          var warningCol = "#f59e0b";  // Amber
          var errorCol = root.bar ? root.bar.urgent : Color.urgent;

          var activeRingColor = defaultTrack;
          if (root.isError) {
            activeRingColor = errorCol;
          } else if (root.isFinished || root.statusCode === "PLUGGED_SYNCED") {
            activeRingColor = successCol;
          } else if (root.statusCode === "PLUGGED_READY") {
            activeRingColor = syncCol;
          } else if (root.statusCode === "PLUGGED_CHARGING") {
            activeRingColor = defaultTrack;
          } else if (root.statusCode === "NOT_PLUGGED_UNSYNCED") {
            activeRingColor = warningCol;
          }

          // 1. Draw track circle
          ctx.beginPath();
          ctx.arc(cx, cy, r, 0, Math.PI * 2);
          ctx.lineWidth = 1.3;
          ctx.strokeStyle = activeRingColor;
          ctx.stroke();

          // 2. Liquid filling up
          var progress = Math.max(0.0, Math.min(1.0, root.displayProgress));
          if (progress > 0.01) {
            ctx.save();

            // Circular clip mask
            ctx.beginPath();
            ctx.arc(cx, cy, r - 0.65, 0, Math.PI * 2);
            ctx.clip();

            if (progress >= 0.98) {
              // Completely filled circle
              ctx.beginPath();
              ctx.arc(cx, cy, r, 0, Math.PI * 2);
              ctx.fillStyle = root.isFinished ? successCol : liquidCol;
              ctx.fill();
            } else {
              var liquidTopY = (cy + r) - ((2.0 * r) * progress);
              var waveAmp = root.isSyncing ? 1.4 : 0.3;

              ctx.beginPath();
              ctx.moveTo(cx - r - 2, cy + r + 2);
              for (var px = cx - r - 2; px <= cx + r + 2; px += 1.5) {
                var py = liquidTopY + Math.sin((px * 0.45) + root.wavePhase) * waveAmp;
                ctx.lineTo(px, py);
              }
              ctx.lineTo(cx + r + 2, cy + r + 2);
              ctx.closePath();

              ctx.fillStyle = root.isFinished ? successCol : liquidCol;
              ctx.fill();
            }

            ctx.restore();

            // 3. Draw outer progress ring
            ctx.beginPath();
            ctx.arc(cx, cy, r, -Math.PI / 2, -Math.PI / 2 + (Math.PI * 2 * progress));
            ctx.lineWidth = 1.8;
            ctx.lineCap = "round";
            ctx.strokeStyle = root.isFinished ? successCol : syncCol;
            ctx.stroke();
          }
        }
      }

      // ── Icon Glyph Overlay ──────────────────────────────────────────────────
      Text {
        id: glyph
        anchors.centerIn: parent
        font.family: "Font Awesome 7 Free Solid"
        font.pixelSize: 10
        renderType: Text.NativeRendering

        text: {
          if (root.isFinished || root.statusCode === "PLUGGED_SYNCED") return "\uf00c"; // Checkmark ✓
          if (root.isSyncing) return "\uf021";  // Spinning sync
          return "\uf021";                     // Sync arrows
        }

        color: {
          if (root.isFinished) return "#ffffff";
          if (root.displayProgress > 0.48) return "#ffffff";
          if (root.isError) return root.bar ? root.bar.urgent : Color.urgent;
          if (root.statusCode === "PLUGGED_SYNCED") return "#10b981";
          if (root.statusCode === "PLUGGED_READY") return "#0ea5e9";
          if (root.statusCode === "PLUGGED_CHARGING") {
            var fg2 = root.bar ? root.bar.barForeground : Color.foreground;
            return Qt.rgba(fg2.r, fg2.g, fg2.b, 0.65);
          }
          if (root.statusCode === "NOT_PLUGGED_UNSYNCED") return "#f59e0b";
          // Dimmed if not plugged in & synced
          var fg = root.bar ? root.bar.barForeground : Color.foreground;
          return Qt.rgba(fg.r, fg.g, fg.b, 0.45);
        }

        rotation: root.isSyncing ? root.spinAngle : 0

        scale: (root.isFinished || root.statusCode === "PLUGGED_SYNCED") ? 1.15 : 1.0
        Behavior on scale {
          NumberAnimation {
            duration: 200
            easing.type: Easing.OutBack
          }
        }
      }
    }
  }
}
