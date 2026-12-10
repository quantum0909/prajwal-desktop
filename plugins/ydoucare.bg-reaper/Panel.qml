import QtQuick
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Panel {
  id: root
  moduleName: "ydoucare.bg-reaper"
  ipcTarget: "ydoucare.bg-reaper"

  property var procList: []
  property var recentLogs: []
  property var selectedPids: ({})
  property int totalCount: 0
  property int staleCount: 0
  property real totalMb: 0
  property string logPath: "~/.local/state/bg-reaper-kills.log"
  property string statusNotice: ""
  property bool killing: false
  property real cacheMb: 0
  property bool cleaningCache: false

  readonly property string reaperBin: "__HOME__/.local/bin/bg-reaper"
  readonly property string notifyBin: "/usr/bin/notify-send"
  readonly property color fg: root.bar ? root.bar.foreground : Commons.Color.foreground
  readonly property color dim: Qt.darker(fg, 1.45)
  readonly property color accent: Commons.Color.accent
  readonly property color urgent: root.bar ? root.bar.urgent : Commons.Color.urgent
  readonly property color warnColor: "#e5a50a"
  readonly property string fontFamily: root.bar ? root.bar.fontFamily : Style.font.family

  readonly property int selectedCount: {
    var n = 0
    for (var i = 0; i < procList.length; i++) {
      if (selectedPids[String(procList[i].pid)]) n++
    }
    return n
  }

  readonly property real selectedMb: {
    var sum = 0
    for (var i = 0; i < procList.length; i++) {
      if (selectedPids[String(procList[i].pid)]) sum += Number(procList[i].total_mb || 0)
    }
    return sum
  }

  function formatMb(mb) {
    var val = Number(mb || 0)
    if (val >= 1024) return (val / 1024).toFixed(2) + " GB"
    return Math.round(val) + " MB"
  }

  function buildTooltip() {
    if (procList.length === 0) {
      return "BG Process Reaper\nNo heavy or stale background processes\nClick: Open Panel · Right-Click: Rescan"
    }
    var lines = []
    lines.push("BG Process Reaper (" + procList.length + " procs · " + formatMb(totalMb) + " total):")
    var cap = Math.min(procList.length, 10)
    for (var i = 0; i < cap; i++) {
      var p = procList[i]
      var mark = p.is_stale ? "!" : "•"
      lines.push(mark + " " + p.name + "  [" + formatMb(p.total_mb) + " · up " + p.uptime_str + "]")
    }
    if (procList.length > cap) {
      lines.push("  ... +" + (procList.length - cap) + " more")
    }
    lines.push("Left-Click: Open Checklist & Kill · Right-Click: Rescan")
    return lines.join("\n")
  }

  function isChecked(pid) {
    return !!selectedPids[String(pid)]
  }

  function togglePid(pid) {
    var key = String(pid)
    var next = Object.assign({}, selectedPids)
    if (next[key]) delete next[key]
    else next[key] = true
    selectedPids = next
  }

  function selectAll() {
    var next = {}
    for (var i = 0; i < procList.length; i++) {
      next[String(procList[i].pid)] = true
    }
    selectedPids = next
  }

  function selectStale() {
    var next = {}
    for (var i = 0; i < procList.length; i++) {
      if (procList[i].is_stale) next[String(procList[i].pid)] = true
    }
    selectedPids = next
  }

  function clearSelection() {
    selectedPids = ({})
  }

  function scan() {
    if (scanProc.running) return
    scanProc.running = true
  }

  function refreshCacheSize() {
    if (cacheSizeProc.running) return
    cacheSizeProc.running = true
  }

  function cleanCache() {
    if (cleaningCache || cleanCacheProc.running) return
    cleaningCache = true
    statusNotice = "Cleaning safe caches..."
    cleanCacheProc.running = true
  }

  function killSelected() {
    if (killing || selectedCount === 0) return
    var pids = []
    for (var i = 0; i < procList.length; i++) {
      var pidStr = String(procList[i].pid)
      if (selectedPids[pidStr]) pids.push(pidStr)
    }
    if (pids.length === 0) return
    killing = true
    statusNotice = "Stopping " + pids.length + " target(s)..."
    killProc.command = [root.reaperBin, "kill", pids.join(",")]
    killProc.running = true
  }

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  Component.onCompleted: scan()
  onOpenedChanged: {
    if (opened) {
      statusNotice = ""
      scan()
      refreshCacheSize()
    }
  }

  Process {
    id: scanProc
    command: [root.reaperBin, "scan"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        if (raw.length === 0 || raw.indexOf("{") !== 0) return
        try {
          var data = JSON.parse(raw)
          var nextList = data.processes || []
          var prunedSel = {}
          for (var i = 0; i < nextList.length; i++) {
            var k = String(nextList[i].pid)
            if (root.selectedPids[k]) prunedSel[k] = true
          }
          root.selectedPids = prunedSel
          root.procList = nextList
          root.totalCount = data.total_count || nextList.length
          root.staleCount = data.stale_count || 0
          root.totalMb = data.total_mb || 0
          root.recentLogs = data.recent_logs || []
          if (data.log_path) root.logPath = data.log_path
        } catch (e) {}
      }
    }
  }

  Process {
    id: killProc
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.killing = false
        var raw = String(text || "").trim()
        try {
          var res = JSON.parse(raw)
          var cnt = res.killed_count || 0
          var mb = Number(res.freed_mb || 0)
          var msg = "Killed " + cnt + " process group(s), freed ~" + root.formatMb(mb) + " (logged)"
          root.statusNotice = msg
          root.selectedPids = ({})
          notifyProc.command = [
            root.notifyBin, "-a", "BG Reaper", "-i", "utilities-system-monitor",
            "BG Process Reaper", msg
          ]
          notifyProc.running = true
        } catch (e) {
          root.statusNotice = "Kill finished; rescanning..."
        }
        root.scan()
      }
    }
    onExited: function(code) {
      if (root.killing) {
        root.killing = false
        root.scan()
      }
    }
  }

  Process {
    id: cacheSizeProc
    command: [root.reaperBin, "cache-size"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        var raw = String(text || "").trim()
        try {
          var res = JSON.parse(raw)
          if (res.cache_mb !== undefined) root.cacheMb = Number(res.cache_mb)
        } catch (e) {}
      }
    }
  }

  Process {
    id: cleanCacheProc
    command: [root.reaperBin, "clean-cache"]
    stdout: StdioCollector {
      waitForEnd: true
      onStreamFinished: {
        root.cleaningCache = false
        var raw = String(text || "").trim()
        try {
          var res = JSON.parse(raw)
          var mb = Number(res.freed_mb || 0)
          var msg = mb >= 1
            ? ("Cleaned safe caches, freed " + root.formatMb(mb) + " (logins kept)")
            : "Safe caches already clean"
          root.statusNotice = msg
          notifyProc.command = [
            root.notifyBin, "-a", "BG Reaper", "-i", "utilities-system-monitor",
            "BG Process Reaper", msg
          ]
          notifyProc.running = true
        } catch (e) {
          root.statusNotice = "Cache clean finished"
        }
        root.refreshCacheSize()
        root.scan()
      }
    }
    onExited: function(code) {
      if (root.cleaningCache) {
        root.cleaningCache = false
        root.refreshCacheSize()
      }
    }
  }

  Process {
    id: notifyProc
  }

  Timer {
    id: pollTimer
    interval: root.opened ? 4000 : 12000
    running: true
    repeat: true
    onTriggered: root.scan()
  }

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "󰃢"
    labelText: root.staleCount > 0 ? String(root.staleCount) : (root.totalCount > 0 ? String(root.totalCount) : "")
    active: root.staleCount > 0 || root.opened
    useActiveColor: true
    activeColor: root.staleCount > 0 ? root.warnColor : root.accent
    dimmed: root.totalCount === 0
    tooltipText: root.buildTooltip()

    onPressed: function(mouseBtn) {
      if (mouseBtn === Qt.RightButton) {
        root.scan()
      } else {
        root.toggle()
      }
    }
  }

  KeyboardPanel {
    id: panel
    anchorItem: button
    owner: root
    bar: root.bar
    open: root.opened
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(450))
    contentHeight: panel.fittedContentHeight(contentCol.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()

      ColumnLayout {
        id: contentCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(8)

        PanelHero {
          Layout.fillWidth: true
          title: "BG Process Reaper"
          meta: root.totalCount + " target(s) · " + root.formatMb(root.totalMb) + " (PSS + Swap)"
          detail: root.staleCount > 0 ? (root.staleCount + " STALE ≥24H") : "CLEAN"
          foreground: root.staleCount > 0 ? root.warnColor : root.fg
          fontFamily: root.fontFamily
          iconComponent: Component {
            Text {
              anchors.centerIn: parent
              text: "󰃢"
              color: root.staleCount > 0 ? root.warnColor : root.accent
              font.pixelSize: Style.font.display
              font.family: root.fontFamily
            }
          }
        }

        PanelSeparator {
          Layout.fillWidth: true
          foreground: root.fg
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            text: "Select All"
            bordered: true
            fontSize: Style.font.caption
            onClicked: root.selectAll()
          }
          Button {
            text: "Stale ≥24h (" + root.staleCount + ")"
            bordered: true
            selected: root.staleCount > 0
            fontSize: Style.font.caption
            onClicked: root.selectStale()
          }
          Button {
            text: "Clear"
            bordered: true
            fontSize: Style.font.caption
            onClicked: root.clearSelection()
          }
          Item { Layout.fillWidth: true }
          PanelActionButton {
            iconText: "󰑐"
            tooltipText: "Rescan background processes"
            foreground: root.fg
            onClicked: root.scan()
          }
        }

        BorderSurface {
          Layout.fillWidth: true
          Layout.preferredHeight: Math.min(Style.space(280), Math.max(Style.space(80), procCol.implicitHeight + Style.space(12)))
          color: Qt.rgba(root.fg.r, root.fg.g, root.fg.b, 0.04)
          borderSpec: Border.controlSpec("normal", root.fg, root.accent)
          radius: Style.cornerRadius

          Text {
            visible: root.procList.length === 0
            anchors.centerIn: parent
            text: "No background RAM hogs detected."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.body
          }

          Flickable {
            anchors.fill: parent
            anchors.margins: Style.space(6)
            contentWidth: width
            contentHeight: procCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            Column {
              id: procCol
              width: parent.width
              spacing: Style.space(4)

              Repeater {
                model: root.procList

                BorderSurface {
                  id: rowItem
                  required property var modelData
                  readonly property bool checked: root.isChecked(modelData.pid)

                  width: procCol.width
                  implicitHeight: Math.max(Style.space(38), rowLayout.implicitHeight + Style.space(10))
                  radius: Style.cornerRadius
                  color: rowMouse.containsMouse
                    ? Style.hoverFillFor(root.fg, root.accent)
                    : (checked ? Style.selectedFillFor(root.fg, root.accent) : "transparent")
                  borderSpec: checked
                    ? Border.controlSpec("selected", root.fg, root.accent)
                    : Border.none()

                  RowLayout {
                    id: rowLayout
                    anchors.left: parent.left
                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    anchors.leftMargin: Style.space(8)
                    anchors.rightMargin: Style.space(8)
                    spacing: Style.space(8)

                    BorderSurface {
                      width: Style.space(16)
                      height: Style.space(16)
                      radius: Math.max(2, Style.cornerRadius / 2)
                      color: rowItem.checked ? Style.selectedFillFor(root.fg, root.accent) : "transparent"
                      borderSpec: rowItem.checked
                        ? Border.controlSpec("selected", root.fg, root.accent)
                        : Border.controlSpec("normal", root.fg, root.accent)

                      Text {
                        visible: rowItem.checked
                        anchors.centerIn: parent
                        text: "✓"
                        color: root.accent
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.caption
                        font.bold: true
                      }
                    }

                    Column {
                      Layout.fillWidth: true
                      spacing: 1

                      Text {
                        width: parent.width
                        text: rowItem.modelData.name
                        color: root.fg
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.bodySmall
                        font.bold: true
                        elide: Text.ElideRight
                      }

                      Text {
                        width: parent.width
                        text: "PID " + rowItem.modelData.pid
                              + (rowItem.modelData.unit ? " · " + rowItem.modelData.unit : "")
                              + " · PSS " + root.formatMb(rowItem.modelData.pss_mb)
                              + (rowItem.modelData.swap_mb >= 1 ? " + ZRAM " + root.formatMb(rowItem.modelData.swap_mb) : "")
                        color: root.dim
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.caption
                        elide: Text.ElideRight
                      }
                    }

                    Column {
                      Layout.alignment: Qt.AlignRight | Qt.AlignVCenter
                      spacing: 1

                      Text {
                        anchors.right: parent.right
                        text: "up " + rowItem.modelData.uptime_str
                        color: rowItem.modelData.is_stale ? root.warnColor : root.dim
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.caption
                        font.bold: rowItem.modelData.is_stale
                      }

                      Text {
                        anchors.right: parent.right
                        text: root.formatMb(rowItem.modelData.total_mb)
                        color: Number(rowItem.modelData.total_mb) >= 150 ? root.urgent : root.fg
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.bodySmall
                        font.bold: true
                      }
                    }
                  }

                  MouseArea {
                    id: rowMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.togglePid(rowItem.modelData.pid)
                  }

                  PanelToolTip {
                    visible: rowMouse.containsMouse
                    text: rowItem.modelData.name
                          + "\nUptime: " + rowItem.modelData.uptime_str
                          + "\nRAM (PSS): " + root.formatMb(rowItem.modelData.pss_mb)
                          + " | ZRAM Swap: " + root.formatMb(rowItem.modelData.swap_mb)
                          + (rowItem.modelData.cmd ? "\nCmd: " + rowItem.modelData.cmd : "")
                    fontFamily: root.fontFamily
                  }
                }
              }
            }
          }
        }

        RowLayout {
          Layout.fillWidth: true
          spacing: Style.space(6)

          Button {
            Layout.fillWidth: true
            bordered: true
            selected: root.selectedCount > 0
            accent: root.selectedCount > 0 ? root.urgent : Commons.Color.accent
            text: root.killing
              ? "Killing selected processes..."
              : (root.selectedCount > 0
                ? "Kill Selected (" + root.selectedCount + " · " + root.formatMb(root.selectedMb) + ")"
                : "Select process(es) above to kill")
            onClicked: root.killSelected()
          }

          Button {
            bordered: true
            selected: root.cacheMb >= 50
            accent: Commons.Color.accent
            text: root.cleaningCache
              ? "Cleaning..."
              : (root.cacheMb >= 1
                ? "Clean Cache (" + root.formatMb(root.cacheMb) + ")"
                : "Clean Cache")
            onClicked: root.cleanCache()
          }
        }

        Text {
          visible: root.statusNotice !== ""
          Layout.fillWidth: true
          text: root.statusNotice
          color: root.accent
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
        }
      }
    }
  }
}
