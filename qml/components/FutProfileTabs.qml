import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui

// Compact pill tab bar matching MatchDetailView & FutStatsView.
Item {
  id: tabBar
  property var tabs: []
  property string activeTab: ""
  property color foreground: "#eeeeee"
  property color accent: Commons.Color.accent
  property string fontFamily: Style.font.family
  signal tabSelected(string key)

  width: parent ? parent.width : 0
  height: Style.space(26)

  Row {
    id: pillRow
    anchors.left: parent.left
    anchors.verticalCenter: parent.verticalCenter
    spacing: Style.space(6)

    Repeater {
      model: tabBar.tabs || []
      delegate: Button {
        required property var modelData
        readonly property string tabKey: String(modelData.key || "")
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        height: Style.space(24)
        text: String(modelData.label || "")
        fontFamily: tabBar.fontFamily
        foreground: tabBar.foreground
        accent: tabBar.foreground
        fontSize: Style.font.caption
        selected: tabBar.activeTab === tabKey
        horizontalPadding: Style.space(10)
        verticalPadding: 0
        onClicked: tabBar.tabSelected(tabKey)
      }
    }
  }

  Rectangle {
    anchors.left: parent.left
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    height: 1
    color: Util.alpha(tabBar.foreground, 0.08)
  }
}
