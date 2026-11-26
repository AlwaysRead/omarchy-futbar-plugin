import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Open-canvas minimalistic label + value metric pair (auto-dims missing "—" values).
Item {
  id: cell
  property string label: ""
  property string value: "—"
  property color foreground: "#eeeeee"
  property color valueColor: foreground
  property string fontFamily: Style.font.family
  property bool heroMetric: false
  property bool centered: false
  readonly property bool isEmpty: value === "" || value === "—"

  implicitHeight: inner.implicitHeight
  height: implicitHeight

  Column {
    id: inner
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(2)

    Text {
      textFormat: Text.PlainText
      width: parent.width
      horizontalAlignment: cell.centered ? Text.AlignHCenter : Text.AlignLeft
      text: cell.label
      font.family: cell.fontFamily
      font.pixelSize: Style.font.caption - 1
      font.bold: true
      color: Qt.darker(cell.foreground, 1.55)
      elide: Text.ElideRight
    }

    Text {
      textFormat: Text.PlainText
      width: parent.width
      horizontalAlignment: cell.centered ? Text.AlignHCenter : Text.AlignLeft
      text: !cell.isEmpty ? cell.value : "—"
      font.family: cell.fontFamily
      font.pixelSize: cell.heroMetric ? Style.font.title : Style.font.bodySmall
      font.bold: !cell.isEmpty
      color: cell.isEmpty ? Qt.darker(cell.foreground, 1.9) : cell.valueColor
      elide: Text.ElideRight
    }
  }
}
