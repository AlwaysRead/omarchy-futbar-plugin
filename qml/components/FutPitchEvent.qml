import QtQuick
import qs.Commons

// Small event markers sit around the kit; exact minutes remain in its tooltip.
Rectangle {
  id: badge
  required property var event
  property string fontFamily: "sans-serif"
  readonly property bool multiple: String(event.label || "").indexOf("×") === 0
  readonly property color ink: event.kind === "subIn" ? "#23a65e" : event.kind === "subOut" ? "#df5262" : "#243830"
  width: multiple ? Style.space(20) : Style.space(16)
  height: Style.space(16)
  radius: height / 2
  color: "#f5faf6"
  border.color: "#d3e3d8"
  border.width: Style.space(1)
  Row {
    anchors.centerIn: parent
    spacing: Style.space(1)
    FutPitchIcon {
      width: badge.multiple ? Style.space(9) : Style.space(11); height: width
      anchors.verticalCenter: parent.verticalCenter
      kind: badge.event.kind
      iconColor: badge.ink
    }
    Text {
      visible: badge.multiple
      anchors.verticalCenter: parent.verticalCenter
      textFormat: Text.PlainText
      text: String(badge.event.label || "").replace("×", "")
      color: badge.ink
      font.family: badge.fontFamily
      font.pixelSize: Style.space(8)
      font.weight: Font.DemiBold
    }
  }
}
