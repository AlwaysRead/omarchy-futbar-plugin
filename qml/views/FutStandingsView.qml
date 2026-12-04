import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"

Column {
  id: standingsView
  property var root: null
  property string viewMode: "table"
  readonly property bool isCupTournament: {
    if (!root || !root.league) return false
    if (root.isTournamentCompetition) return root.isTournamentCompetition(root.league)
    return true
  }
  width: parent ? parent.width : 0
  spacing: Style.space(12)
  FutRequestStatus {
    id: standingsRequestStatus
    visible: standingsView.viewMode === "table" && !!standingsRequestStatus.failure
    request: root ? root.standingsRequest : null
    error: root ? root.standingsError : ""
    hasData: root ? root.standings.length > 0 : false
    foreground: root ? root.contentForeground : "#eeeeee"
    fontFamily: root ? root.contentFontFamily : Style.font.family
    onRetryRequested: if (root) { root.loadStandings(true) }
  }

  FutRequestStatus {
    id: bracketRequestStatus
    visible: standingsView.viewMode === "bracket" && !!root && !!bracketRequestStatus.failure
    request: root ? (root.bracketRequests.filter(function(r) { return r.errorText !== "" })[0] || root.bracketRequests[0]) : null
    error: root ? root.tournamentBracketError : ""
    hasData: root ? root.tournamentSeasonBracket.length > 0 : false
    foreground: root ? root.contentForeground : "#eeeeee"
    fontFamily: root ? root.contentFontFamily : Style.font.family
    onRetryRequested: if(root) root.loadTournamentBracket(true)
  }

  visible: root ? (root.showStandings && !root.showMatchDetail && !root.showTrending) : false
  onVisibleChanged: {
    if (visible && standingsView.isCupTournament && root && root.loadTournamentBracket) {
      root.loadTournamentBracket()
    }
  }

  component LoadingOverlay: FutLoadingOverlay { root: standingsView.root }

  readonly property real standingsRowHeight: root ? root.standingsRowHeight : Style.space(28)
  readonly property real standingsStatWidth: root ? root.standingsStatWidth : Style.space(26)
  readonly property real standingsRankWidth: root ? root.standingsRankWidth : Style.space(24)
  readonly property real standingsRankGap: root ? root.standingsRankGap : Style.space(10)
  readonly property real standingsLogoWidth: root ? root.standingsLogoWidth : Style.space(16)
  readonly property real standingsRowWidth: standingsTable ? standingsTable.contentWidth : Style.space(348)
  readonly property real standingsTeamWidth: standingsRowWidth - standingsRankWidth - standingsRankGap - standingsLogoWidth - 8 * standingsStatWidth

  Item {
    width: parent.width
    height: Math.max(Style.space(260), standingsInnerCol.implicitHeight)

    Column {
      id: standingsInnerCol
      width: parent.width
      spacing: Style.space(12)
      opacity: (root && root.standingsLoading && root.standings.length === 0) ? 0.15 : ((root && root.standingsLoading) ? 0.85 : 1.0)
      Behavior on opacity { NumberAnimation { duration: 180 } }

      Row {
        width: parent.width
        spacing: Style.space(8)

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: tooltipText || text || "Action"

          id: prevSeasonButton
          width: Style.space(22)
          height: Style.space(22)
          iconText: ""
          tooltipText: "Older season"
          fontFamily: root ? root.contentFontFamily : Style.font.family
          foreground: root ? root.contentForeground : Commons.Color.foreground
          accent: root ? root.contentForeground : Commons.Color.foreground
          iconSize: Style.font.caption
          horizontalPadding: 0
          verticalPadding: 0
          onClicked: {
            if (root) {
              root.standingsSeasonOffset += (root.seasonStep ? root.seasonStep() : 1)
              root.loadStandings()
            }
          }
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: tooltipText || text || "Action"

          id: seasonChip
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(52)
          height: Style.space(22)
          text: root ? root.seasonChipLabel(root.standingsSeasonOffset) : ""
          tooltipText: "Standings season"
          fontFamily: root ? root.contentFontFamily : Style.font.family
          foreground: root ? root.contentForeground : Commons.Color.foreground
          accent: root ? root.contentForeground : Commons.Color.foreground
          fontSize: Style.font.caption
          horizontalPadding: 0
          verticalPadding: 0
          onClicked: {
            if (root) {
              root.standingsSeasonOffset = 0
              root.loadStandings()
            }
          }
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: tooltipText || text || "Action"

          id: nextSeasonButton
          width: Style.space(22)
          height: Style.space(22)
          iconText: ""
          tooltipText: "Newer season"
          fontFamily: root ? root.contentFontFamily : Style.font.family
          foreground: root ? root.contentForeground : Commons.Color.foreground
          accent: root ? root.contentForeground : Commons.Color.foreground
          iconSize: Style.font.caption
          horizontalPadding: 0
          verticalPadding: 0
          enabled: root ? root.standingsSeasonOffset > 0 : false
          opacity: enabled ? 1 : 0.35
          onClicked: {
            if (root) {
              root.standingsSeasonOffset = Math.max(0, root.standingsSeasonOffset - (root.seasonStep ? root.seasonStep() : 1))
              root.loadStandings()
            }
          }
        }

        Item {
          width: Math.max(0, parent.width - Style.space(120) - (tableModeBtn.implicitWidth + bracketModeBtn.implicitWidth + Style.space(6)))
          height: 1
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: tooltipText || text || "Action"

          id: tableModeBtn
          height: Style.space(22)
          text: "Table"
          fontSize: Style.font.caption - 1
          fontFamily: root ? root.contentFontFamily : Style.font.family
          foreground: root ? root.contentForeground : Commons.Color.foreground
          accent: root ? root.contentForeground : Commons.Color.foreground
          selected: standingsView.viewMode === "table"
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          visible: (root && root.standings.length > 0) && standingsView.isCupTournament
          onClicked: standingsView.viewMode = "table"
        }

        Button {
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: tooltipText || text || "Action"

          id: bracketModeBtn
          height: Style.space(22)
          text: "Bracket"
          fontSize: Style.font.caption - 1
          fontFamily: root ? root.contentFontFamily : Style.font.family
          foreground: root ? root.contentForeground : Commons.Color.foreground
          accent: root ? root.contentForeground : Commons.Color.foreground
          selected: standingsView.viewMode === "bracket"
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          visible: standingsView.isCupTournament
          onClicked: {
            standingsView.viewMode = "bracket"
            if (root && root.loadTournamentBracket) root.loadTournamentBracket()
          }
        }
      }
      Flickable {
        id: groupsFlickable
        width: parent.width
        height: Style.space(26)
        contentWidth: groupsRow.implicitWidth
        contentHeight: height
        clip: true
        interactive: true
        flickableDirection: Flickable.HorizontalFlick
        boundsBehavior: Flickable.DragOverBounds
        visible: root ? (standingsView.viewMode === "table" && root.standingsGroups.length > 1) : false

        Row {
          id: groupsRow
          height: parent.height
          spacing: Style.space(6)

          Repeater {
            model: standingsView.visible && standingsView.viewMode === "table" ? (root ? root.standingsGroups : []).slice(0, 32) : []

            Button {
              focusable: true
              Accessible.role: Accessible.Button
              Accessible.name: tooltipText || text || "Action"

              height: Style.space(24)
              text: root ? root.sanitizePlainText(String(modelData.name || modelData.shortName || "")) : ""
              tooltipText: root ? root.sanitizePlainText(String(modelData.name || "")) : ""
              fontFamily: root ? root.contentFontFamily : Style.font.family
              foreground: root ? root.contentForeground : Commons.Color.foreground
              accent: root ? root.contentForeground : Commons.Color.foreground
              fontSize: Style.font.caption
              horizontalPadding: Style.space(10)
              verticalPadding: 0
              selected: root ? root.standingsGroupIndex === index : false
              onClicked: if (root) root.standingsGroupIndex = index
            }
          }
        }
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        opacity: root ? (root.standingsLoading ? 0.4 + 0.6 * root._pulse : 1.0) : 1.0
        text: root ? (root.standingsLoading ? "Fetching standings…"
          : (root.standingsError !== "" ? root.standingsError
          : (root.standings.length === 0 ? "No standings available" : ""))) : ""
        color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.5)
        font.family: root ? root.contentFontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
        visible: standingsView.viewMode === "table" && text !== ""
      }

      Flickable {
        id: standingsTable
        width: parent.width
        height: visible ? (headerRow.implicitHeight + (root ? root.standings.length : 0) * standingsView.standingsRowHeight) : 0
        clip: true
        interactive: contentWidth > width
        contentWidth: Math.max(width, Style.space(348))
        flickableDirection: Flickable.HorizontalFlick
        contentHeight: headerRow.implicitHeight + (root ? root.standings.length : 0) * standingsView.standingsRowHeight
        visible: standingsView.viewMode === "table" && (root ? root.standings.length > 0 : false)

        Column {
          width: standingsTable.contentWidth
          spacing: 0

          Row {
            id: headerRow
            width: parent.width
            height: Style.space(26)
            Text {
              textFormat: Text.PlainText
              width: standingsView.standingsRankWidth
              height: parent.height
              text: "#"
              color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.6)
              font.family: root ? root.contentFontFamily : Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
              horizontalAlignment: Text.AlignRight
              verticalAlignment: Text.AlignVCenter
            }
            Item { width: standingsView.standingsRankGap; height: 1 }
            Item { width: standingsView.standingsLogoWidth; height: 1 }
            Text {
              textFormat: Text.PlainText
              width: standingsView.standingsTeamWidth
              height: parent.height
              text: "Team"
              color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.6)
              font.family: root ? root.contentFontFamily : Style.font.family
              font.pixelSize: Style.font.caption
              font.bold: true
              verticalAlignment: Text.AlignVCenter
            }
            Repeater {
              model: standingsView.visible && standingsView.viewMode === "table" ? (root ? root.standingsColumns : []).slice(0, 16) : []
              Text {
                textFormat: Text.PlainText
                width: standingsView.standingsStatWidth
                height: parent.height
                text: modelData.label
                color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.6)
                font.family: root ? root.contentFontFamily : Style.font.family
                font.pixelSize: Style.font.caption
                font.bold: true
                horizontalAlignment: Text.AlignRight
                verticalAlignment: Text.AlignVCenter
              }
            }
          }

          Repeater {
            model: standingsView.visible && standingsView.viewMode === "table" ? (root ? root.standings : []).slice(0, 64) : []
            width: parent.width

            Rectangle {
              id: rowRect
              readonly property var entry: modelData
              readonly property bool canOpenClub: !!(root && entry && entry.teamId && String(entry.teamId) !== "")
              readonly property bool favorite: root ? root.isFavoriteStanding(modelData) : false
              readonly property color zoneColor: root ? root.standingsZoneColor(modelData) : "transparent"
              readonly property bool hasZone: root ? root.standingsZoneFor(modelData) !== "" : false
              readonly property color rowAccent: favorite
                ? (hasZone ? zoneColor : (root ? root.favoriteTeamAccent : Commons.Color.accent)) : "transparent"
              readonly property color rowTint: favorite
                ? (hasZone ? Util.alpha(zoneColor, 0.45) : (root ? root.favoriteTeamTint : "transparent")) : "transparent"
              width: parent.width
              height: standingsView.standingsRowHeight
              radius: Style.cornerRadius
              color: (rowAction.containsMouse && canOpenClub && !favorite)
                ? Util.alpha(root ? root.contentForeground : Commons.Color.foreground, 0.06)
                : rowTint
              Behavior on color { ColorAnimation { duration: 120 } }

              FutActionArea {
                id: rowAction
                anchors.fill: parent
                enabled: rowRect.canOpenClub
                hoverEnabled: rowRect.canOpenClub
                cursorShape: rowRect.canOpenClub ? Qt.PointingHandCursor : Qt.ArrowCursor
                actionLabel: "Open " + String(rowRect.entry.teamName || "club") + " profile"
                onActivated: if (root && root.openStandingsClubProfile) root.openStandingsClubProfile(rowRect.entry)
              }

              Rectangle {
                id: zoneBar
                visible: rowRect.hasZone
                width: 3
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                radius: 1
                color: rowRect.zoneColor
              }

              Rectangle {
                id: zoneFavoriteThemeBar
                visible: rowRect.favorite && !rowRect.hasZone
                width: 3
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.left: parent.left
                radius: 1
                color: root ? root.favoriteTeamAccent : Commons.Color.accent
              }

              Row {
                width: parent.width
                height: parent.height

                Row {
                  width: standingsView.standingsRankWidth
                  height: parent.height
                  spacing: Style.space(1)
                  layoutDirection: Qt.RightToLeft

                  Text {
                    textFormat: Text.PlainText
                    anchors.verticalCenter: parent.verticalCenter
                    text: rowRect.entry.rank
                    color: rowRect.favorite ? rowRect.rowAccent : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.5)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: rowRect.favorite
                  }

                  Text {
                    textFormat: Text.PlainText
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property real rc: (rowRect.entry.stats && rowRect.entry.stats.rankChange) ? parseFloat(rowRect.entry.stats.rankChange) : 0
                    visible: !isNaN(rc) && rc !== 0
                    text: rc > 0 ? "▲" : "▼"
                    color: rc > 0 ? (root ? root.favoriteTeamAccent : Commons.Color.accent) : Qt.rgba(0.9, 0.3, 0.3, 0.85)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption - 4
                  }
                }
                Item { width: standingsView.standingsRankGap; height: 1 }
                FutRemoteImage {
                  width: standingsView.standingsLogoWidth
                  height: width
                  anchors.verticalCenter: parent.verticalCenter
                  remoteSource: rowRect.entry.logo
                  fillMode: Image.PreserveAspectFit
                  sourceSize.width: 64
                  sourceSize.height: 64
                  asynchronous: true
                  cache: true
                  mipmap: true
                  smooth: true
                  visible: true
                }
                Row {
                  width: standingsView.standingsTeamWidth
                  height: parent.height
                  spacing: Style.space(3)
                  clip: true

                  Text {
                    id: standingsTeamNameText
                    textFormat: Text.PlainText
                    anchors.verticalCenter: parent.verticalCenter
                    text: rowRect.entry.teamName
                    color: rowRect.favorite ? rowRect.rowAccent : (root ? root.contentForeground : Commons.Color.foreground)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: rowRect.favorite
                    elide: Text.ElideRight
                    maximumLineCount: 1
                    width: Math.min(implicitWidth, parent.width - (deductionBadge.visible ? (deductionBadge.width + parent.spacing) : 0))
                  }

                  Rectangle {
                    id: deductionBadge
                    anchors.verticalCenter: parent.verticalCenter
                    readonly property string ded: (rowRect.entry.stats && rowRect.entry.stats.deductions && rowRect.entry.stats.deductions !== "0" && rowRect.entry.stats.deductions !== "0.0")
                      ? String(rowRect.entry.stats.deductions) : ""
                    visible: ded !== ""
                    height: Style.space(13)
                    width: dedText.implicitWidth + Style.space(6)
                    radius: Style.space(2)
                    color: Qt.rgba(0.9, 0.3, 0.3, 0.15)
                    border.width: 1
                    border.color: Qt.rgba(0.9, 0.3, 0.3, 0.35)

                    Text {
                      id: dedText
                      textFormat: Text.PlainText
                      anchors.centerIn: parent
                      text: deductionBadge.ded.startsWith("-") ? (deductionBadge.ded + "p") : ("-" + deductionBadge.ded + "p")
                      color: Qt.rgba(0.95, 0.35, 0.35, 0.95)
                      font.family: root ? root.contentFontFamily : Style.font.family
                      font.pixelSize: Style.font.caption - 3
                      font.bold: true
                    }
                  }
                }
                Repeater {
                  model: standingsView.visible && standingsView.viewMode === "table" ? (root ? root.standingsColumns : []).slice(0, 16) : []
                  Text {
                    textFormat: Text.PlainText
                    width: standingsView.standingsStatWidth
                    height: rowRect.height
                    text: root ? root.statFor(rowRect.entry.stats, modelData.name) : ""
                    color: rowRect.favorite ? rowRect.rowAccent : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.5)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption
                    font.bold: rowRect.favorite
                    horizontalAlignment: Text.AlignRight
                    verticalAlignment: Text.AlignVCenter
                  }
                }
              }
            }
          }
        }
      }

      FutBracketView {
        id: standingsBracketView
        root: standingsView.root
        bracketData: (root && root.tournamentSeasonBracket) ? root.tournamentSeasonBracket : []
        visible: standingsView.viewMode === "bracket" && standingsView.isCupTournament && (root && root.tournamentSeasonBracket && root.tournamentSeasonBracket.length > 0)
      }

      Text {
        textFormat: Text.PlainText
        width: parent.width
        text: (root && root.tournamentBracketLoading)
          ? "Loading tournament bracket…"
          : ("Knockout stage for the " + (root ? root.seasonChipLabel(root.standingsSeasonOffset) : "") + " season is not available yet")
        color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.5)
        font.family: root ? root.contentFontFamily : Style.font.family
        font.pixelSize: Style.font.caption
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
        visible: standingsView.viewMode === "bracket" && standingsView.isCupTournament && (!root || !root.tournamentSeasonBracket || root.tournamentSeasonBracket.length === 0)
      }
      Flow {
        width: parent.width
        spacing: Style.space(14)
        visible: standingsView.viewMode === "table" && (root ? (root.standings.length > 0 && root.standingsLegend.length > 0) : false)
        Repeater {
          model: standingsView.visible && standingsView.viewMode === "table" ? (root ? root.standingsLegend : []).slice(0, 32) : []
          Row {
            spacing: Style.space(5)
            Rectangle {
              width: 8
              height: 8
              anchors.verticalCenter: parent.verticalCenter
              radius: 2
              color: modelData.color
            }
            Text {
              textFormat: Text.PlainText
              text: modelData.label
              color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.8)
              font.family: root ? root.contentFontFamily : Style.font.family
              font.pixelSize: Style.font.caption
            }
          }
        }
      }
    }

    LoadingOverlay {
      active: root ? ((root.standingsLoading && root.standings.length === 0) || (standingsView.viewMode === "bracket" && root.tournamentBracketLoading && (!root.tournamentSeasonBracket || root.tournamentSeasonBracket.length === 0))) : false
      text: (root && root.tournamentBracketLoading && standingsView.viewMode === "bracket") ? "Loading tournament bracket…" : "Fetching standings…"
    }
  }
}
