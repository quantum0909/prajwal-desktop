import QtQuick
import qs.Commons
import qs.Ui

BarWidget {
  id: root
  moduleName: "ydoucare.ai-launcher"

  implicitWidth: button.implicitWidth
  implicitHeight: button.implicitHeight

  // The plugin is cloned as a complete directory by `omarchy plugin add`, so
  // the launcher travels with the widget instead of relying on a system path.
  readonly property string launcherPath: Qt.resolvedUrl("bin/omarchy-ai-launcher").toString().replace("file://", "")

  Translations { id: strings; directory: Qt.resolvedUrl("i18n") }

  WidgetButton {
    id: button
    anchors.fill: parent
    bar: root.bar
    text: "AI"
    tooltipText: strings.t("tooltip")

    onPressed: function(mouseButton) {
      if (mouseButton === Qt.LeftButton && root.bar)
        root.bar.run("/usr/bin/env bash " + root.launcherPath)
    }
  }
}
