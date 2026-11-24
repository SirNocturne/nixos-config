import Quickshell
import Quickshell.Wayland
import QtQuick
import qs.modules
import qs.config
import qs.theme

ShellRoot {
  Variants {
    model: Quickshell.screens

    Scope {
      id: scope
      required property ShellScreen modelData

      PanelWindow {
        id: win
        screen: scope.modelData
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "punkshell-drawers"

        anchors { top: true; bottom: true; left: true; right: true }

        // Whole window minus the hole = only the frame takes input
        mask: Region {
          x: frame.holeX
          y: frame.holeY
          width: frame.holeWidth
          height: frame.holeHeight
          intersection: Intersection.Xor
        }

        DesktopFrame {
          id: frame
          anchors.fill: parent
          borderThickness: Config.borderThickness
          leftInset: Config.barWidth
          chamfer: Config.cornerCut
          color: Colors.frame
        }
      }

      component ExclusionZone: PanelWindow {
        screen: scope.modelData
        mask: Region {}
        implicitWidth: 1
        implicitHeight: 1
        exclusiveZone: Config.borderThickness
      }

      ExclusionZone { anchors.left: true; exclusiveZone: Config.barWidth }
      ExclusionZone { anchors.top: true }
      ExclusionZone { anchors.right: true }
      ExclusionZone { anchors.bottom: true }
    }
  }
}
