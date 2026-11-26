import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"

// Pure open-canvas minimalistic Club Header + Follow Pin + Tabs (zero heavy gradients/boxes).
Column {
  id: hero
  property var root: null
  readonly property var profile: root ? root.selectedClubProfile : null
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color clubBrandColor: root ? root.safeClubAccent(profile && profile.color ? profile.color : "", root.favoriteTeamAccent) : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family

  width: parent ? parent.width : 0
  spacing: Style.space(10)

  Item {
    width: parent.width
    implicitHeight: Math.max(clubRow.implicitHeight, clubProfileFavBtn.height)

    Row {
      id: clubRow
      anchors.left: parent.left
      anchors.right: clubProfileFavBtn.left
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(12)

      FutRemoteImage {
        width: Style.space(52)
        height: width
        anchors.verticalCenter: parent.verticalCenter
        remoteSource: (hero.profile && hero.profile.logo) ? String(hero.profile.logo) : ""
        fillMode: Image.PreserveAspectFit
        sourceSize: Qt.size(256, 256)
        mipmap: true
        smooth: true
        visible: true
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
            text: (hero.profile && hero.profile.displayName) ? String(hero.profile.displayName) : ""
            color: hero.fg
            font.family: hero.fontFam
            font.pixelSize: Style.font.body
            font.bold: true
            elide: Text.ElideRight
            width: Math.min(implicitWidth, parent.width - (abbrevText.visible ? abbrevText.implicitWidth + parent.spacing : 0))
          }

          Text {
            id: abbrevText
            textFormat: Text.PlainText
            anchors.baseline: parent.children[0].baseline
            text: (hero.profile && hero.profile.abbreviation) ? String(hero.profile.abbreviation) : ""
            color: hero.clubBrandColor
            font.family: hero.fontFam
            font.pixelSize: Style.font.bodySmall
            font.bold: true
            visible: text !== ""
          }
        }

        Text {
          textFormat: Text.PlainText
          width: parent.width
          text: {
            if (!hero.profile) return ""
            var base = ""
            if (hero.profile.standingSummary) base = hero.profile.standingSummary
            else if (hero.profile.leagueSlug && root) base = root.leagueLabel(hero.profile.leagueSlug)
            else base = hero.profile.leagueName || ""
            if (hero.profile.nickname && hero.profile.nickname !== "") {
              base = base !== "" ? (base + " · \"" + hero.profile.nickname + "\"") : ("\"" + hero.profile.nickname + "\"")
            }
            return base
          }
          color: Qt.darker(hero.fg, 1.3)
          font.family: hero.fontFam
          font.pixelSize: Style.font.caption
          elide: Text.ElideRight
          visible: text !== ""
        }

        Text {
          textFormat: Text.PlainText
          width: parent.width
          visible: text !== ""
          text: {
            if (!hero.profile) return ""
            var parts = []
            if (hero.profile.record) parts.push(hero.profile.record)
            if (hero.profile.venue) parts.push(hero.profile.venue)
            if (hero.profile.manager) parts.push("Mgr: " + hero.profile.manager)
            return parts.join(" · ")
          }
          color: Qt.darker(hero.fg, 1.5)
          font.family: hero.fontFam
          font.pixelSize: Style.font.caption - 1
          elide: Text.ElideRight
        }
      }
    }

    Item {
      id: clubProfileFavBtn
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      width: Style.space(26)
      height: width

      readonly property bool isPrimaryFav: {
        if (!hero.profile || !root) return false
        var pKey = root.primaryItemKey()
        var cId = String(hero.profile.id || "")
        var cName = String(hero.profile.displayName || "").toLowerCase()
        var cKey = root.itemKey(cName, hero.profile.leagueSlug || "", false)
        return pKey === cKey || (cId !== "" && pKey.indexOf(cId) !== -1)
      }

      readonly property bool isFollowedFav: {
        if (!hero.profile || !root) return false
        if (isPrimaryFav) return true
        var cId = String(hero.profile.id || "")
        var cName = String(hero.profile.displayName || "").toLowerCase()
        var list = root.allFollowedTabs()
        for (var i = 0; i < list.length; i++) {
          var t = list[i]
          if (t.followLeague) continue
          if (cId !== "" && String(t.teamId || "") === cId) return true
          if (cName !== "" && t.teamName && t.teamName.toLowerCase() === cName) return true
        }
        return false
      }

      Rectangle {
        anchors.fill: parent
        radius: width / 2
        color: clubProfileFavBtn.isPrimaryFav
          ? Util.alpha(hero.clubBrandColor, 0.2)
          : (favMouse.containsMouse ? Util.alpha(hero.fg, 0.08) : Util.alpha(hero.fg, 0.03))
        Behavior on color { ColorAnimation { duration: (root && root.reducedMotion) ? 0 : 120 } }
      }

      Text {
        textFormat: Text.PlainText
        anchors.centerIn: parent
        text: clubProfileFavBtn.isPrimaryFav ? "" : ""
        font.family: "Symbols Nerd Font, " + hero.fontFam
        font.pixelSize: Style.font.caption
        color: clubProfileFavBtn.isPrimaryFav
          ? "#f59e0b"
          : (clubProfileFavBtn.isFollowedFav ? hero.clubBrandColor : (favMouse.containsMouse ? hero.fg : Qt.darker(hero.fg, 1.45)))
      }

      MouseArea {
        id: favMouse
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        activeFocusOnTab: true
        Accessible.role: Accessible.Button
        Accessible.name: "Follow or promote club; Delete to unfollow"
        Accessible.onPressAction: activate(false)
        Keys.onReturnPressed: activate(false)
        Keys.onEnterPressed: activate(false)
        Keys.onSpacePressed: activate(false)
        Keys.onDeletePressed: activate(true)
        onClicked: function(mouse) { activate(mouse.button === Qt.RightButton) }

        function activate(remove) {
          if (!hero.profile || !root) return
          var dName = hero.profile.displayName || ""
          var lSlug = hero.profile.leagueSlug || ""
          var cId = hero.profile.id || ""
          if (remove) {
            if (clubProfileFavBtn.isFollowedFav && (!clubProfileFavBtn.isPrimaryFav || root.allFollowedTabs().length > 1)) {
              root.removeFollowedTeam(dName, lSlug)
              root.notify("Club Unpinned", dName + " removed from followed tabs", "")
            }
            return
          }
          if (clubProfileFavBtn.isPrimaryFav) {
            root.notify("Primary Club", dName + " is already your primary bar club", "")
          } else if (clubProfileFavBtn.isFollowedFav) {
            root.promoteToPrimary(dName, lSlug, cId, false)
            root.notify("Primary Club Set", dName + " set as primary bar club", "")
          } else {
            root.addFollowedTeam(dName, lSlug, cId)
            root.notify("Club Pinned", dName + " added to your followed tabs", "")
          }
        }
      }
    }
  }

  FutProfileTabs {
    width: parent.width
    tabs: [
      { key: "overview", label: "Overview" },
      { key: "squad", label: "Squad" },
      { key: "fixtures", label: "Fixtures" }
    ]
    activeTab: root ? root.searchClubCardTab : "overview"
    foreground: hero.fg
    accent: hero.clubBrandColor
    fontFamily: hero.fontFam
    onTabSelected: function(key) {
      if (root) root.searchClubCardTab = key
    }
  }
}
