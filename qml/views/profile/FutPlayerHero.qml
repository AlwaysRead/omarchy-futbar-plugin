import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"

// Pure open-canvas minimalistic Player Header + Tabs (zero outer boxes or gradients).
Column {
  id: hero
  property var root: null
  readonly property var profile: root ? root.selectedPlayerProfile : null
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color brandAccent: root ? root.favoriteTeamAccent : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family

  width: parent ? parent.width : 0
  spacing: Style.space(10)

  Row {
    width: parent.width
    spacing: Style.space(12)

    Item {
      width: Style.space(52)
      height: width
      anchors.verticalCenter: parent.verticalCenter
      readonly property bool hasHeadshot: !!(hero.profile && hero.profile.headshot && String(hero.profile.headshot) !== "" && playerHeadshotImg.status === Image.Ready)

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: Util.alpha(hero.fg, 0.05)
        visible: !parent.hasHeadshot

        Text {
          textFormat: Text.PlainText
          anchors.centerIn: parent
          text: ""
          font.family: hero.fontFam
          font.pixelSize: Style.space(22)
          color: Util.alpha(hero.fg, 0.28)
        }
      }

      FutRemoteImage {
        id: playerHeadshotImg
        anchors.fill: parent
        remoteSource: (hero.profile && hero.profile.headshot) ? String(hero.profile.headshot) : ""
        fillMode: Image.PreserveAspectFit
        mipmap: true
        smooth: true
        visible: true
      }
    }

    Column {
      anchors.verticalCenter: parent.verticalCenter
      width: Math.max(0, parent.width - Style.space(64))
      spacing: Style.space(3)

      Row {
        width: parent.width
        spacing: Style.space(6)

        Text {
          textFormat: Text.PlainText
          text: (hero.profile && hero.profile.fullName) ? String(hero.profile.fullName) : ""
          color: hero.fg
          font.family: hero.fontFam
          font.pixelSize: Style.font.body
          font.bold: true
          elide: Text.ElideRight
          width: Math.min(implicitWidth, parent.width - (jerseyTxt.visible ? jerseyTxt.implicitWidth + parent.spacing : 0))
        }

        Text {
          id: jerseyTxt
          textFormat: Text.PlainText
          anchors.baseline: parent.children[0].baseline
          text: (hero.profile && hero.profile.jersey && hero.profile.jersey !== "") ? ("#" + hero.profile.jersey) : ""
          color: hero.brandAccent
          font.family: hero.fontFam
          font.pixelSize: Style.font.bodySmall
          font.bold: true
          visible: text !== ""
        }
      }

      Item {
        id: clubPosContainer
        width: parent.width
        height: clubPosRow.implicitHeight
        visible: clubPosTxt.text !== ""
        readonly property bool clickableClub: !!(hero.profile && hero.profile.teamId && String(hero.profile.teamId) !== "")

        Row {
          id: clubPosRow
          width: parent.width
          spacing: Style.space(6)

          FutRemoteImage {
            width: Style.space(15)
            height: width
            anchors.verticalCenter: parent.verticalCenter
            visible: !!(hero.profile && hero.profile.teamCrest && hero.profile.teamCrest !== "")
            remoteSource: (hero.profile && hero.profile.teamCrest) ? String(hero.profile.teamCrest) : ""
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(96, 96)
            mipmap: true
            smooth: true
          }

          Text {
            id: clubPosTxt
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - (hero.profile && hero.profile.teamCrest && hero.profile.teamCrest !== "" ? Style.space(21) : 0))
            text: {
              if (!hero.profile) return ""
              var cName = hero.profile.teamName || ""
              var pos = hero.profile.position || ""
              var suffix = (hero.profile.teamId && String(hero.profile.teamId) !== "" && cName !== "") ? " ›" : ""
              return cName !== "" ? (pos !== "" ? (cName + suffix + " · " + pos) : (cName + suffix)) : pos
            }
            color: (clubPosContainer.clickableClub && clubPosArea.containsMouse) ? hero.brandAccent : Qt.darker(hero.fg, 1.3)
            font.family: hero.fontFam
            font.pixelSize: Style.font.caption
            elide: Text.ElideRight
          }
        }

        FutActionArea {
          id: clubPosArea
          anchors.fill: parent
          enabled: parent.clickableClub
          hoverEnabled: true
          cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
          actionLabel: "Open current club profile"
          onActivated: {
            if (root && hero.profile && hero.profile.teamId) {
              root.openClubSearchDetail({
                id: String(hero.profile.teamId),
                displayName: String(hero.profile.teamName || ""),
                image: String(hero.profile.teamCrest || ""),
                leagueSlug: String(hero.profile.leagueSlug || root.statsPlayerLeague || "")
              })
            }
          }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(6)
        visible: natStatusTxt.text !== ""

        FutRemoteImage {
          width: Style.space(16)
          height: Style.space(11)
          anchors.verticalCenter: parent.verticalCenter
          visible: !!(hero.profile && hero.profile.flag && hero.profile.flag !== "")
          remoteSource: (hero.profile && hero.profile.flag) ? String(hero.profile.flag) : ""
          fillMode: Image.PreserveAspectFit
          sourceSize: Qt.size(96, 64)
          mipmap: true
          smooth: true
        }

        Text {
          id: natStatusTxt
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          width: Math.max(0, parent.width - (hero.profile && hero.profile.flag && hero.profile.flag !== "" ? Style.space(22) : 0))
          text: {
            if (!hero.profile) return ""
            var nat = hero.profile.citizenship || ""
            var st = hero.profile.status || ""
            return nat !== "" ? (st !== "" ? (nat + " · " + st) : nat) : st
          }
          color: Qt.darker(hero.fg, 1.5)
          font.family: hero.fontFam
          font.pixelSize: Style.font.caption - 1
          elide: Text.ElideRight
        }
      }
    }
  }

  FutProfileTabs {
    width: parent.width
    tabs: [
      { key: "info", label: "Info" },
      { key: "stats", label: "Stats" },
      { key: "matches", label: "Matches" }
    ]
    activeTab: root ? root.searchPlayerCardTab : "info"
    foreground: hero.fg
    accent: hero.brandAccent
    fontFamily: hero.fontFam
    onTabSelected: function(key) {
      if (!root) return
      root.searchPlayerCardTab = key
      if (key === "stats") {
        root.ensurePlayerStats()
        root.ensureClubNames()
      }
    }
  }
}
