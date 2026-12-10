import QtQuick
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pipewire
import qs.Ui
import qs.Commons

Panel {
  id: root
  moduleName: "ydoucare.audio-switch"
  ipcTarget: "ydoucare.audio-switch"

  readonly property var sink: Pipewire.defaultAudioSink
  readonly property bool isHdmi: sink && String(sink.name || "").indexOf("hdmi") !== -1
  readonly property string currentSourceName: isHdmi ? "HDMI Output" : "System Audio"
  readonly property string currentSourceDetail: isHdmi ? "Digital Stereo (External Display)" : "Speakers & Headphones"
  readonly property string currentIcon: isHdmi ? "\uf0379" : "\uf02cb" // 󰍹 : 󰋋

  BarIconButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: root.currentIcon
    tooltipText: "Audio Output: " + root.currentSourceName + "\n(Left-click: popup · Right-click: toggle)"

    onPressed: function(b) {
      if (b === Qt.RightButton) {
        Quickshell.execDetached(["__HOME__/.local/bin/omarchy-audio-switch", "toggle"])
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
    contentWidth: panel.fittedContentWidth(Style.space(320))
    contentHeight: panel.fittedContentHeight(panelColumn.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      onCloseRequested: root.close()

      Column {
        id: panelColumn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        spacing: Style.space(12)

        // Header: current status
        Item {
          width: parent.width
          implicitHeight: Math.max(heroIcon.implicitHeight, heroLabels.implicitHeight)

          Text {
            id: heroIcon
            textFormat: Text.PlainText
            text: root.currentIcon
            color: root.bar.foreground
            font.family: root.bar.fontFamily
            font.pixelSize: Style.font.display
            anchors.left: parent.left
            anchors.verticalCenter: parent.verticalCenter
          }

          Column {
            id: heroLabels
            anchors.left: heroIcon.right
            anchors.leftMargin: Style.space(10)
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(2)

            Text {
              textFormat: Text.PlainText
              text: "AUDIO OUTPUT"
              color: root.bar.foreground
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.title
              font.bold: true
            }

            Text {
              textFormat: Text.PlainText
              text: root.currentSourceName + " (" + (root.isHdmi ? "HDMI" : "Analog") + ")"
              color: Qt.darker(root.bar.foreground, 1.4)
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.caption
            }
          }
        }

        PanelSeparator {
          foreground: root.bar.foreground
        }

        // Section header
        PanelSectionHeader {
          text: "SELECT OUTPUT SOURCE"
          foreground: root.bar.foreground
          fontFamily: root.bar.fontFamily
        }

        // Output options list
        Column {
          width: parent.width
          spacing: Style.space(8)

          // Option 1: System Audio
          CursorSurface {
            id: systemRow
            width: parent.width
            implicitHeight: Style.space(50)
            current: !root.isHdmi
            foreground: root.bar.foreground
            outline: true

            Row {
              anchors.fill: parent
              anchors.leftMargin: Style.space(12)
              anchors.rightMargin: Style.space(12)
              spacing: Style.space(12)

              Text {
                textFormat: Text.PlainText
                text: "\uf02cb" // 󰋋
                color: root.bar.foreground
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.title
                width: Style.space(24)
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
              }

              Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.space(2)
                width: parent.width - Style.space(24) - Style.space(40) - Style.space(24)

                Text {
                  textFormat: Text.PlainText
                  text: "System Audio"
                  color: root.bar.foreground
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: !root.isHdmi
                }

                Text {
                  textFormat: Text.PlainText
                  text: "Speakers & Headphones"
                  color: Qt.darker(root.bar.foreground, 1.4)
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.caption
                }
              }

              Text {
                textFormat: Text.PlainText
                text: !root.isHdmi ? "✓" : ""
                color: Color.accent
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.title
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                Quickshell.execDetached(["__HOME__/.local/bin/omarchy-audio-switch", "system"])
                root.close()
              }
            }
          }

          // Option 2: HDMI Output
          CursorSurface {
            id: hdmiRow
            width: parent.width
            implicitHeight: Style.space(50)
            current: root.isHdmi
            foreground: root.bar.foreground
            outline: true

            Row {
              anchors.fill: parent
              anchors.leftMargin: Style.space(12)
              anchors.rightMargin: Style.space(12)
              spacing: Style.space(12)

              Text {
                textFormat: Text.PlainText
                text: "\uf0379" // 󰍹
                color: root.bar.foreground
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.title
                width: Style.space(24)
                horizontalAlignment: Text.AlignHCenter
                anchors.verticalCenter: parent.verticalCenter
              }

              Column {
                anchors.verticalCenter: parent.verticalCenter
                spacing: Style.space(2)
                width: parent.width - Style.space(24) - Style.space(40) - Style.space(24)

                Text {
                  textFormat: Text.PlainText
                  text: "HDMI Output"
                  color: root.bar.foreground
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: root.isHdmi
                }

                Text {
                  textFormat: Text.PlainText
                  text: "Digital Stereo (External Display)"
                  color: Qt.darker(root.bar.foreground, 1.4)
                  font.family: root.bar.fontFamily
                  font.pixelSize: Style.font.caption
                }
              }

              Text {
                textFormat: Text.PlainText
                text: root.isHdmi ? "✓" : ""
                color: Color.accent
                font.family: root.bar.fontFamily
                font.pixelSize: Style.font.title
                font.bold: true
                anchors.verticalCenter: parent.verticalCenter
              }
            }

            MouseArea {
              anchors.fill: parent
              hoverEnabled: true
              cursorShape: Qt.PointingHandCursor
              onClicked: {
                Quickshell.execDetached(["__HOME__/.local/bin/omarchy-audio-switch", "hdmi"])
                root.close()
              }
            }
          }
        }

        // Quick toggle button at bottom
        CursorSurface {
          id: toggleBtn
          width: parent.width
          implicitHeight: Style.space(36)
          foreground: root.bar.foreground
          outline: true

          Row {
            anchors.centerIn: parent
            spacing: Style.space(8)

            Text {
              textFormat: Text.PlainText
              text: "\uf0ec" // ⇄ exchange
              color: Color.accent
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.caption
              anchors.verticalCenter: parent.verticalCenter
            }

            Text {
              textFormat: Text.PlainText
              text: "Quick Toggle (System ⇄ HDMI)"
              color: root.bar.foreground
              font.family: root.bar.fontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              anchors.verticalCenter: parent.verticalCenter
            }
          }

          MouseArea {
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
              Quickshell.execDetached(["__HOME__/.local/bin/omarchy-audio-switch", "toggle"])
              root.close()
            }
          }
        }
      }
    }
  }
}
