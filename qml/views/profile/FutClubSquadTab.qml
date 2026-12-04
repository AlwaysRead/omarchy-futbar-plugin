import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"

// Ultra-minimalistic open-canvas Club Squad view matching FutStatsView & FutStandingsView.
Column {
  id: squadTab
  property var root: null
  readonly property var profile: root ? root.selectedClubProfile : null
  readonly property var currentSquadList: root ? root.activeSquadList() : []
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color accentColor: root ? root.safeClubAccent(profile && profile.color ? profile.color : "", root.favoriteTeamAccent) : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family
  readonly property int initialSquadRows: 20
  readonly property int maxSquadRows: 40
  property int visibleSquadCount: initialSquadRows
  readonly property var displayedSquadList: currentSquadList ? currentSquadList.slice(0, Math.min(visibleSquadCount, maxSquadRows)) : []

  onCurrentSquadListChanged: visibleSquadCount = initialSquadRows

  width: parent ? parent.width : 0
  spacing: Style.space(10)

  FutSectionHeader {
    title: "SQUAD ROSTER"
    trailing: {
      var count = squadTab.currentSquadList ? squadTab.currentSquadList.length : 0
      var t = count + " Players"
      if (squadTab.profile && squadTab.profile.nationalitiesCount > 0) t += " · " + squadTab.profile.nationalitiesCount + " Nations"
      if (squadTab.profile && squadTab.profile.averageAge) t += " · Avg " + squadTab.profile.averageAge + "y"
      return t
    }
    foreground: squadTab.fg
    trailingColor: squadTab.accentColor
    fontFamily: squadTab.fontFam
  }

  Flickable {
    width: parent.width
    height: Style.space(24)
    contentWidth: posRow.implicitWidth
    contentHeight: height
    flickableDirection: Flickable.HorizontalFlick
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Row {
      id: posRow
      spacing: Style.space(4)

      Repeater {
        model: [
          { key: "all", label: "All", field: "rosterAll" },
          { key: "gk", label: "GK", field: "rosterGoalkeepers" },
          { key: "def", label: "DEF", field: "rosterDefenders" },
          { key: "mid", label: "MID", field: "rosterMidfielders" },
          { key: "fwd", label: "FWD", field: "rosterForwards" }
        ]
        delegate: Button {
          required property var modelData
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          height: Style.space(22)
          fontSize: Style.font.caption - 1
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          text: modelData.label + " (" + (squadTab.profile && squadTab.profile[modelData.field] ? squadTab.profile[modelData.field].length : 0) + ")"
          selected: !!(root && root.clubSquadPositionFilter === modelData.key)
          fontFamily: squadTab.fontFam
          foreground: squadTab.fg
          accent: squadTab.fg
          onClicked: { if (root) root.clubSquadPositionFilter = modelData.key }
        }
      }
    }
  }

  Text {
    textFormat: Text.PlainText
    width: parent.width
    text: (root && root.searchClubRosterRequest && root.searchClubRosterRequest.running) ? "Loading squad roster…" : "No players found in this category"
    font.family: squadTab.fontFam
    font.pixelSize: Style.font.caption
    color: Qt.darker(squadTab.fg, 1.5)
    horizontalAlignment: Text.AlignHCenter
    visible: !squadTab.currentSquadList || squadTab.currentSquadList.length === 0
  }

  Text {
    objectName: "rosterTruncatedNotice"
    textFormat: Text.PlainText
    width: parent.width
    text: squadTab.profile ? ("Showing the first " + squadTab.maxSquadRows + " of " + squadTab.profile.squadSize + " players.") : ""
    font.family: squadTab.fontFam
    font.pixelSize: Style.font.caption - 1
    color: Qt.darker(squadTab.fg, 1.4)
    horizontalAlignment: Text.AlignHCenter
    visible: !!(squadTab.profile && squadTab.profile.rosterTruncated)
  }

  // Tabular Column Header matching FutStatsView & FutStandingsView
  Row {
    width: parent.width
    height: Style.space(16)
    leftPadding: Style.space(6)
    rightPadding: Style.space(6)
    spacing: Style.space(8)
    visible: squadTab.currentSquadList && squadTab.currentSquadList.length > 0

    Text { textFormat: Text.PlainText; width: Style.space(20); text: "#"; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(squadTab.fg, 1.65); horizontalAlignment: Text.AlignHCenter }
    Item { width: Style.space(22); height: 1 }
    Text { textFormat: Text.PlainText; width: Math.max(0, parent.width - Style.space(168)); text: "PLAYER"; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(squadTab.fg, 1.65) }
    Text { textFormat: Text.PlainText; width: Style.space(60); text: "NAT"; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(squadTab.fg, 1.65) }
    Text { textFormat: Text.PlainText; width: Style.space(26); text: "AGE"; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(squadTab.fg, 1.65); horizontalAlignment: Text.AlignRight }
  }

  Column {
    width: parent.width
    spacing: Style.space(2)

    Repeater {
      objectName: "squadRosterRows"
      model: squadTab.visible ? squadTab.displayedSquadList : []
      delegate: Rectangle {
        required property var modelData
        required property int index
        width: parent.width
        height: Style.space(34)
        radius: Style.space(4)
        color: squadItemArea.containsMouse ? Util.alpha(squadTab.fg, 0.06) : Util.alpha(squadTab.fg, index % 2 === 0 ? 0.025 : 0.0)
        Behavior on color { ColorAnimation { duration: (root && root.reducedMotion) ? 0 : 100 } }

        Row {
          anchors.fill: parent
          anchors.leftMargin: Style.space(6)
          anchors.rightMargin: Style.space(6)
          spacing: Style.space(8)

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(20)
            horizontalAlignment: Text.AlignHCenter
            text: (modelData.jersey && modelData.jersey !== "—") ? modelData.jersey : "—"
            font.pixelSize: Style.font.caption - 1
            font.bold: true
            color: squadTab.accentColor
            font.family: squadTab.fontFam
          }

          Item {
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(22)
            height: width
            FutRemoteImage { objectName: "squadHeadshot"; anchors.fill: parent; remoteSource: modelData.headshot || ""; fillMode: Image.PreserveAspectFit; mipmap: true; smooth: true }
            Text { textFormat: Text.PlainText; anchors.centerIn: parent; text: ""; font.family: squadTab.fontFam; font.pixelSize: Style.space(12); color: Util.alpha(squadTab.fg, 0.25); visible: !modelData.headshot || String(modelData.headshot) === "" }
          }

          Column {
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - Style.space(156))
            spacing: 0
            Text { textFormat: Text.PlainText; width: parent.width; text: modelData.name || ""; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption; font.bold: true; color: squadItemArea.containsMouse ? squadTab.accentColor : squadTab.fg; elide: Text.ElideRight }
            Text { textFormat: Text.PlainText; width: parent.width; text: (modelData.statsSummary && modelData.statsSummary !== "") ? (modelData.position + " · " + modelData.statsSummary) : (modelData.position || ""); font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 2; color: Qt.darker(squadTab.fg, 1.45); elide: Text.ElideRight }
          }

          Row {
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(60)
            spacing: Style.space(4)
            FutRemoteImage { objectName: "squadFlag"; anchors.verticalCenter: parent.verticalCenter; width: Style.space(16); height: Style.space(11); remoteSource: modelData.flag || ""; fillMode: Image.PreserveAspectFit; sourceSize: Qt.size(80, 56); mipmap: true; smooth: true }
            Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: parent.width - Style.space(20); text: modelData.country || ""; font.family: squadTab.fontFam; font.pixelSize: Style.font.caption - 2; color: Qt.darker(squadTab.fg, 1.5); elide: Text.ElideRight }
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(26)
            horizontalAlignment: Text.AlignRight
            text: (modelData.age && modelData.age !== "—") ? (modelData.age + "y") : "—"
            font.family: squadTab.fontFam
            font.pixelSize: Style.font.caption - 1
            color: Qt.darker(squadTab.fg, 1.4)
          }
        }

        FutActionArea {
          id: squadItemArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          actionLabel: "Open " + String(modelData.name || "player") + " profile"
          onActivated: {
            if (root && modelData.id && modelData.id !== "") {
              if (squadTab.profile) root.clubProfileHistory = squadTab.profile
              root.openPlayerSearchDetail({
                id: modelData.id,
                displayName: modelData.name,
                subtitle: squadTab.profile ? squadTab.profile.displayName : "",
                description: squadTab.profile ? squadTab.profile.leagueName : "",
                teamId: squadTab.profile ? String(squadTab.profile.id || "") : "",
                leagueSlug: squadTab.profile ? String(squadTab.profile.leagueSlug || "") : "",
                image: modelData.headshot,
                type: "player",
                webUrl: ""
              })
            }
          }
        }
      }
    }
  }

  Button {
    objectName: "showMoreSquadPlayers"
    focusable: true
    width: parent.width
    visible: squadTab.displayedSquadList.length < squadTab.currentSquadList.length
    text: "Show " + Math.min(squadTab.initialSquadRows, squadTab.currentSquadList.length - squadTab.displayedSquadList.length) + " more players"
    Accessible.name: text
    onClicked: squadTab.visibleSquadCount = Math.min(squadTab.maxSquadRows, squadTab.visibleSquadCount + squadTab.initialSquadRows)
  }
}
