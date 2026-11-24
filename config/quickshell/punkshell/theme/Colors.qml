pragma Singleton

import Quickshell
import Quickshell.Io
import QtQuick

Singleton {
  id: root

  readonly property color frame:            "#" + palette.frame
  readonly property color surface:          "#" + palette.surface
  readonly property color surfaceHigh:      "#" + palette.surfaceHigh
  readonly property color outline:          "#" + palette.outline
  readonly property color primary:          "#" + palette.primary
  readonly property color primaryContent:   "#" + palette.onPrimary
  readonly property color secondary:        "#" + palette.secondary
  readonly property color secondaryContent: "#" + palette.onSecondary
  readonly property color warning:          "#" + palette.warning
  readonly property color text:             "#" + palette.text
  readonly property color textMuted:        "#" + palette.textMuted

  FileView {
    path: Quickshell.shellPath("theme/palette.json")
    blockLoading: true
    watchChanges: true
    onFileChanged: reload()

    adapter: JsonAdapter {
      id: palette
      // Defaults act as a fallback if the file or a key is missing
      property string frame:            "160b0e"
      property string surface:          "241418"
      property string surfaceHigh:      "2e1a20"
      property string outline:          "3d1e26"
      property string primary:          "ff2a4b"
      property string primaryContent:   "160b0e"
      property string secondary:        "00f0ff"
      property string secondaryContent: "160b0e"
      property string warning:          "fcee0a"
      property string text:             "f5e6e8"
      property string textMuted:        "9e7b82"
    }
  }
}
