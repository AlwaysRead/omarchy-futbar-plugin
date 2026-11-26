import QtQuick
import qs.Commons
import qs.Ui

// Airy showcase section header matching MatchDetailView & FutTrendingView.
Item {
  id: header
  property string title: ""
  property string trailing: ""
  property color foreground: "#eeeeee"
  property color trailingColor: Qt.darker(foreground, 1.45)
  property string fontFamily: Style.font.family

  width: parent ? parent.width : 0
  height: Math.max(titleTxt.implicitHeight, trailingTxt.implicitHeight, Style.space(18))

  Text {
    id: titleTxt
    anchors.left: parent.left
    anchors.right: trailingTxt.visible ? trailingTxt.left : parent.right
    anchors.rightMargin: trailingTxt.visible ? Style.space(8) : 0
    anchors.verticalCenter: parent.verticalCenter
    textFormat: Text.PlainText
    text: header.title
    font.family: header.fontFamily
    font.pixelSize: Style.font.caption
    font.bold: true
    font.letterSpacing: 0.5
    color: Qt.darker(header.foreground, 1.4)
    elide: Text.ElideRight
  }

  Text {
    id: trailingTxt
    anchors.right: parent.right
    anchors.verticalCenter: parent.verticalCenter
    visible: header.trailing !== ""
    textFormat: Text.PlainText
    text: header.trailing
    font.family: header.fontFamily
    font.pixelSize: Style.font.caption - 1
    font.bold: true
    color: header.trailingColor
    elide: Text.ElideRight
  }
}
