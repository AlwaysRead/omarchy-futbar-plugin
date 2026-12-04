import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"
import "../../services/FutNetwork.js" as FutNetwork

// Ultra-minimalistic open-canvas Club Fixtures view.
Column {
  id: fixturesTab
  property var root: null
  readonly property var profile: root ? root.selectedClubProfile : null
  readonly property var currentClubFixtures: root ? root.activeClubFixturesList() : []
  readonly property var currentClubFixture: {
    var list = currentClubFixtures
    if (!list || list.length === 0 || !root) return null
    var idx = Math.max(0, Math.min(root.clubFixtureCarouselIndex, list.length - 1))
    return list[idx]
  }
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color accentColor: root ? root.safeClubAccent(profile && profile.color ? profile.color : "", root.favoriteTeamAccent) : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family
  property bool showAllFixtures: false

  width: parent ? parent.width : 0
  spacing: Style.space(10)

  Item {
    width: parent.width
    height: Style.space(22)

    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(6)

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        height: Style.space(22)
        fontSize: Style.font.caption - 1
        horizontalPadding: Style.space(8)
        verticalPadding: 0
        text: "Upcoming (" + (fixturesTab.profile && fixturesTab.profile.upcomingFixtures ? fixturesTab.profile.upcomingFixtures.length : 0) + ")"
        selected: !!(root && root.clubFixtureViewMode === "upcoming")
        fontFamily: fixturesTab.fontFam
        foreground: fixturesTab.fg
        accent: fixturesTab.fg
        onClicked: if (root) { fixturesTab.showAllFixtures = false; root.clubFixtureViewMode = "upcoming"; root.clubFixtureCarouselIndex = 0 }
      }

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: text
        height: Style.space(22)
        fontSize: Style.font.caption - 1
        horizontalPadding: Style.space(8)
        verticalPadding: 0
        text: "Results (" + (fixturesTab.profile && fixturesTab.profile.recentMatches ? fixturesTab.profile.recentMatches.length : 0) + ")"
        selected: !!(root && root.clubFixtureViewMode === "results")
        fontFamily: fixturesTab.fontFam
        foreground: fixturesTab.fg
        accent: fixturesTab.fg
        onClicked: if (root) { fixturesTab.showAllFixtures = false; root.clubFixtureViewMode = "results"; root.clubFixtureCarouselIndex = 0 }
      }
    }

    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(4)
      visible: fixturesTab.currentClubFixtures.length > 1

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: "Previous fixture"
        height: Style.space(22)
        width: Style.space(22)
        iconText: ""
        fontFamily: fixturesTab.fontFam
        foreground: fixturesTab.fg
        accent: fixturesTab.fg
        fontSize: Style.font.caption - 1
        iconSize: Style.space(9)
        horizontalPadding: 0
        verticalPadding: 0
        enabled: !!(root && root.clubFixtureCarouselIndex > 0)
        opacity: enabled ? 1.0 : 0.35
        onClicked: if (root) root.clubFixtureCarouselIndex = Math.max(0, root.clubFixtureCarouselIndex - 1)
      }

      Text {
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        text: root ? ((root.clubFixtureCarouselIndex + 1) + "/" + Math.max(1, fixturesTab.currentClubFixtures.length)) : ""
        font.pixelSize: Style.font.caption - 1
        color: Qt.darker(fixturesTab.fg, 1.5)
        font.family: fixturesTab.fontFam
      }

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: "Next fixture"
        height: Style.space(22)
        width: Style.space(22)
        iconText: ""
        fontFamily: fixturesTab.fontFam
        foreground: fixturesTab.fg
        accent: fixturesTab.fg
        fontSize: Style.font.caption - 1
        iconSize: Style.space(9)
        horizontalPadding: 0
        verticalPadding: 0
        enabled: !!(root && root.clubFixtureCarouselIndex < fixturesTab.currentClubFixtures.length - 1)
        opacity: enabled ? 1.0 : 0.35
        onClicked: if (root) root.clubFixtureCarouselIndex = Math.min(fixturesTab.currentClubFixtures.length - 1, root.clubFixtureCarouselIndex + 1)
      }
    }
  }

  // Active Matchup Block
  Rectangle {
    width: parent.width
    height: activeFixCol.implicitHeight + Style.space(18)
    radius: Style.space(6)
    color: Util.alpha(fixturesTab.fg, 0.03)
    visible: !!fixturesTab.currentClubFixture

    Column {
      id: activeFixCol
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.margins: Style.space(10)
      spacing: Style.space(8)

      Item {
        width: parent.width
        height: Style.space(14)
        Text { textFormat: Text.PlainText; anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; text: fixturesTab.currentClubFixture ? String(fixturesTab.currentClubFixture.competition || "").toUpperCase() : ""; font.pixelSize: Style.font.caption - 2; font.bold: true; color: fixturesTab.accentColor; font.family: fixturesTab.fontFam; elide: Text.ElideRight; width: parent.width * 0.5 }
        Text { textFormat: Text.PlainText; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; text: fixturesTab.currentClubFixture ? (fixturesTab.currentClubFixture.date + (fixturesTab.currentClubFixture.time !== "" ? (" · " + fixturesTab.currentClubFixture.time) : "")) : ""; font.pixelSize: Style.font.caption - 2; color: Qt.darker(fixturesTab.fg, 1.45); font.family: fixturesTab.fontFam; elide: Text.ElideRight; width: parent.width * 0.5; horizontalAlignment: Text.AlignRight }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)

        Item {
          id: homeTeamBox
          anchors.verticalCenter: parent.verticalCenter
          width: (parent.width - Style.space(48) - parent.spacing * 2) / 2
          height: Style.space(30)
          readonly property bool isOpponent: !!(fixturesTab.currentClubFixture && !fixturesTab.currentClubFixture.isHome && fixturesTab.currentClubFixture.oppId && String(fixturesTab.currentClubFixture.oppId) !== "")
          opacity: (isOpponent && homeTeamMouse.containsMouse) ? 0.72 : 1.0

          Row {
            anchors.fill: parent
            spacing: Style.space(6)
            FutRemoteImage { anchors.verticalCenter: parent.verticalCenter; width: Style.space(26); height: width; remoteSource: fixturesTab.visible && fixturesTab.currentClubFixture ? (fixturesTab.currentClubFixture.homeLogo || "") : ""; fillMode: Image.PreserveAspectFit; mipmap: true; smooth: true }
            Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: parent.width - Style.space(32); text: fixturesTab.currentClubFixture ? String(fixturesTab.currentClubFixture.homeTeam || "") : ""; color: (homeTeamBox.isOpponent && homeTeamMouse.containsMouse) ? fixturesTab.accentColor : fixturesTab.fg; font.family: fixturesTab.fontFam; font.pixelSize: Style.font.caption; font.bold: true; elide: Text.ElideRight }
          }

          FutActionArea {
            id: homeTeamMouse
            anchors.fill: parent
            enabled: homeTeamBox.isOpponent
            cursorShape: homeTeamBox.isOpponent ? Qt.PointingHandCursor : Qt.ArrowCursor
            hoverEnabled: true
            actionLabel: "Open opponent club profile"
            onActivated: {
              var fix = fixturesTab.currentClubFixture
              if (root && fix && fix.oppId) {
                root.openClubSearchDetail({ id: fix.oppId, displayName: fix.homeTeam || fix.oppName, image: fix.homeLogo || fix.oppLogo, leagueSlug: fix.oppLeagueSlug || "" })
              }
            }
          }
        }

        Item {
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(48)
          height: Style.space(22)
          Text {
            textFormat: Text.PlainText
            anchors.centerIn: parent
            text: (fixturesTab.currentClubFixture && fixturesTab.currentClubFixture.isCompleted && fixturesTab.currentClubFixture.score) ? String(fixturesTab.currentClubFixture.score) : "vs"
            font.pixelSize: (fixturesTab.currentClubFixture && fixturesTab.currentClubFixture.isCompleted) ? Style.font.body : Style.font.caption
            font.bold: true
            color: (fixturesTab.currentClubFixture && fixturesTab.currentClubFixture.isCompleted) ? fixturesTab.fg : Qt.darker(fixturesTab.fg, 1.45)
            font.family: fixturesTab.fontFam
          }
        }

        Item {
          id: awayTeamBox
          anchors.verticalCenter: parent.verticalCenter
          width: (parent.width - Style.space(48) - parent.spacing * 2) / 2
          height: Style.space(30)
          readonly property bool isOpponent: !!(fixturesTab.currentClubFixture && fixturesTab.currentClubFixture.isHome && fixturesTab.currentClubFixture.oppId && String(fixturesTab.currentClubFixture.oppId) !== "")
          opacity: (isOpponent && awayTeamMouse.containsMouse) ? 0.72 : 1.0

          Row {
            anchors.fill: parent
            spacing: Style.space(6)
            Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: parent.width - Style.space(32); horizontalAlignment: Text.AlignRight; text: fixturesTab.currentClubFixture ? String(fixturesTab.currentClubFixture.awayTeam || "") : ""; color: (awayTeamBox.isOpponent && awayTeamMouse.containsMouse) ? fixturesTab.accentColor : fixturesTab.fg; font.family: fixturesTab.fontFam; font.pixelSize: Style.font.caption; font.bold: true; elide: Text.ElideRight }
            FutRemoteImage { anchors.verticalCenter: parent.verticalCenter; width: Style.space(26); height: width; remoteSource: fixturesTab.visible && fixturesTab.currentClubFixture ? (fixturesTab.currentClubFixture.awayLogo || "") : ""; fillMode: Image.PreserveAspectFit; mipmap: true; smooth: true }
          }

          FutActionArea {
            id: awayTeamMouse
            anchors.fill: parent
            enabled: awayTeamBox.isOpponent
            cursorShape: awayTeamBox.isOpponent ? Qt.PointingHandCursor : Qt.ArrowCursor
            hoverEnabled: true
            actionLabel: "Open opponent club profile"
            onActivated: {
              var fix = fixturesTab.currentClubFixture
              if (root && fix && fix.oppId) {
                root.openClubSearchDetail({ id: fix.oppId, displayName: fix.awayTeam || fix.oppName, image: fix.awayLogo || fix.oppLogo, leagueSlug: fix.oppLeagueSlug || "" })
              }
            }
          }
        }
      }

      Item {
        readonly property bool hasBroadcast: !!(fixturesTab.currentClubFixture && !fixturesTab.currentClubFixture.isCompleted && fixturesTab.currentClubFixture.broadcast)
        readonly property bool hasMatchId: !!(fixturesTab.currentClubFixture && fixturesTab.currentClubFixture.id && String(fixturesTab.currentClubFixture.id) !== "")
        visible: hasBroadcast || hasMatchId
        width: parent.width
        height: Math.max(broadcastTxt.implicitHeight, matchDetailTxt.implicitHeight, Style.space(16))

        Text {
          id: broadcastTxt
          visible: parent.hasBroadcast
          anchors.left: parent.left
          anchors.right: matchDetailArea.visible ? matchDetailArea.left : parent.right
          anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          textFormat: Text.PlainText
          text: "Broadcast: " + (fixturesTab.currentClubFixture ? String(fixturesTab.currentClubFixture.broadcast || "") : "")
          font.pixelSize: Style.font.caption - 2
          color: Qt.darker(fixturesTab.fg, 1.5)
          font.family: fixturesTab.fontFam
          elide: Text.ElideRight
        }

        FutActionArea {
          id: matchDetailArea
          visible: parent.hasMatchId
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          width: matchDetailTxt.implicitWidth + Style.space(4)
          height: Style.space(16)
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          actionLabel: "Open match detail"
          onActivated: {
            var fix = fixturesTab.currentClubFixture
            if (root && fix && fix.id) {
              root.openMatchDetail({
                id: String(fix.id),
                competitionSlug: String(fix.competitionSlug || (fixturesTab.profile ? fixturesTab.profile.leagueSlug : "") || ""),
                state: fix.isCompleted ? "post" : "pre",
                status: fix.isCompleted ? "Full Time" : "Scheduled",
                dateText: fix.date || "",
                timeText: fix.time || "",
                homeName: fix.homeTeam || "",
                awayName: fix.awayTeam || "",
                homeLogo: fix.homeLogo || "",
                awayLogo: fix.awayLogo || ""
              })
            }
          }

          Text {
            id: matchDetailTxt
            textFormat: Text.PlainText
            anchors.centerIn: parent
            text: "Match details ›"
            font.pixelSize: Style.font.caption - 2
            font.bold: true
            color: matchDetailArea.containsMouse ? fixturesTab.fg : fixturesTab.accentColor
            font.family: fixturesTab.fontFam
          }
        }
      }
    }
  }

  // Schedule List
  Column {
    width: parent.width
    spacing: Style.space(2)
    visible: fixturesTab.currentClubFixtures.length > 1

    Repeater {
      model: fixturesTab.visible ? (fixturesTab.showAllFixtures ? fixturesTab.currentClubFixtures : fixturesTab.currentClubFixtures.slice(0, 6)) : []
      delegate: Rectangle {
        required property var modelData
        required property int index
        readonly property bool isCurrent: !!(root && root.clubFixtureCarouselIndex === index)
        readonly property string outcome: (modelData.isCompleted && modelData.outcome) ? String(modelData.outcome).toUpperCase() : ""
        width: parent.width
        height: Style.space(26)
        radius: Style.space(4)
        color: isCurrent ? Util.alpha(fixturesTab.accentColor, 0.12) : (fixRowMouse.containsMouse ? Util.alpha(fixturesTab.fg, 0.05) : Util.alpha(fixturesTab.fg, index % 2 === 0 ? 0.02 : 0.0))
        Behavior on color { ColorAnimation { duration: (root && root.reducedMotion) ? 0 : 100 } }

        Rectangle {
          visible: outcome === "W" || outcome === "L" || outcome === "D"
          anchors.left: parent.left
          anchors.top: parent.top
          anchors.bottom: parent.bottom
          anchors.topMargin: Style.space(5)
          anchors.bottomMargin: Style.space(5)
          width: 2
          radius: 1
          color: outcome === "W" ? "#22c55e" : (outcome === "L" ? "#ef4444" : Qt.darker(fixturesTab.fg, 1.6))
        }

        Row {
          anchors.fill: parent
          anchors.leftMargin: Style.space(8)
          anchors.rightMargin: Style.space(6)
          spacing: Style.space(8)
          Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: Style.space(54); text: modelData.date || ""; font.pixelSize: Style.font.caption - 1; color: isCurrent ? fixturesTab.accentColor : Qt.darker(fixturesTab.fg, 1.5); font.family: fixturesTab.fontFam; elide: Text.ElideRight }
          Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: Math.max(0, parent.width - Style.space(110)); text: (modelData.homeTeam || "") + " – " + (modelData.awayTeam || ""); font.pixelSize: Style.font.caption - 1; font.bold: isCurrent; color: isCurrent ? fixturesTab.fg : Qt.darker(fixturesTab.fg, 1.2); font.family: fixturesTab.fontFam; elide: Text.ElideRight }
          Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: Style.space(38); horizontalAlignment: Text.AlignRight; text: (modelData.isCompleted && modelData.score) ? String(modelData.score) : (modelData.time || "—"); font.pixelSize: Style.font.caption - 1; font.bold: !!(modelData.isCompleted); color: isCurrent ? fixturesTab.accentColor : Qt.darker(fixturesTab.fg, 1.45); font.family: fixturesTab.fontFam }
        }

        FutActionArea {
          id: fixRowMouse
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          actionLabel: "Select fixture"
          onActivated: if (root) root.clubFixtureCarouselIndex = index
        }
      }
    }

    FutActionArea {
      id: showAllFixturesArea
      visible: fixturesTab.currentClubFixtures.length > 6
      width: parent.width
      height: Style.space(20)
      hoverEnabled: true
      cursorShape: Qt.PointingHandCursor
      actionLabel: fixturesTab.showAllFixtures ? "Show fewer fixtures" : "Show all fixtures"
      onActivated: fixturesTab.showAllFixtures = !fixturesTab.showAllFixtures

      Text {
        textFormat: Text.PlainText
        anchors.centerIn: parent
        text: fixturesTab.showAllFixtures ? "Show fewer" : ("Show all (" + fixturesTab.currentClubFixtures.length + ")")
        font.pixelSize: Style.font.caption - 1
        font.bold: true
        color: showAllFixturesArea.containsMouse ? fixturesTab.accentColor : Qt.darker(fixturesTab.fg, 1.45)
        font.family: fixturesTab.fontFam
      }
    }
  }

  Text {
    textFormat: Text.PlainText
    width: parent.width
    horizontalAlignment: Text.AlignHCenter
    text: (root && root.clubFixtureViewMode === "results") ? "No recent match results available" : "No upcoming fixtures scheduled"
    font.family: fixturesTab.fontFam
    font.pixelSize: Style.font.caption
    color: Qt.darker(fixturesTab.fg, 1.5)
    visible: !fixturesTab.currentClubFixture
  }

  Button {
    focusable: true
    Accessible.role: Accessible.Button
    Accessible.name: text
    width: parent.width
    iconText: "󰖟"
    text: "View Official Clubhouse on ESPN"
    fontFamily: fixturesTab.fontFam
    foreground: fixturesTab.fg
    accent: fixturesTab.fg
    fontSize: Style.font.caption
    iconSize: Style.font.caption
    horizontalPadding: Style.space(8)
    verticalPadding: Style.space(4)
    visible: !!(fixturesTab.profile && fixturesTab.profile.webUrl && fixturesTab.profile.webUrl !== "")
    onClicked: {
      if (fixturesTab.profile && fixturesTab.profile.webUrl) {
        var url = FutNetwork.safeProfileUrl(fixturesTab.profile.webUrl)
        if (url !== "") Qt.openUrlExternally(url)
      }
    }
  }
}
