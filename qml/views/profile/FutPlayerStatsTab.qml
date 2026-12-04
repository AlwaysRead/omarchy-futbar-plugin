import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"

// Clean un-crowded Player Stats layout with dedicated Season row and symmetric Per-90 row.
Column {
  id: statsTab
  property var root: null
  readonly property var profile: root ? root.selectedPlayerProfile : null
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color accentColor: root ? root.favoriteTeamAccent : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family
  readonly property bool isGk: !!(root && root.isPlayerGoalkeeper && root.isPlayerGoalkeeper())
  readonly property bool isCareer: !!(root && root.searchPlayerStatsTab === "career")
  readonly property var seasonComps: root ? root.currentSeasonComps() : []
  readonly property var stat4: root ? root.stat4Active() : ({ label: "PASS %", value: "" })

  function per90(val) {
    if (!statsTab.profile || statsTab.isCareer) return "—"
    var mins = parseFloat(statsTab.profile.seasonMinutes || "0")
    var n = parseFloat(val || "0")
    if (!isFinite(mins) || mins < 45 || !isFinite(n)) return "—"
    return ((n / mins) * 90).toFixed(2)
  }

  width: parent ? parent.width : 0
  spacing: Style.space(12)

  Item {
    id: animState
    property real pulseOpacity: 1.0
    property real transitionOpacity: 1.0
    Timer { id: quickTimer; interval: 180; onTriggered: animState.transitionOpacity = 1.0 }
    SequentialAnimation on pulseOpacity {
      running: !!(statsTab.visible && root && root.playerStatsLoading && !root.reducedMotion)
      loops: Animation.Infinite
      NumberAnimation { from: 1.0; to: 0.45; duration: 480 }
      NumberAnimation { from: 0.45; to: 1.0; duration: 480 }
    }
    Connections {
      target: root
      function onPlayerStatsLoadingChanged() {
        if (root && !root.playerStatsLoading) { animState.pulseOpacity = 1.0; animState.transitionOpacity = 1.0 }
      }
    }
    function trigger() { animState.transitionOpacity = 0.45; quickTimer.restart() }
  }

  // Row 1: Header + Un-crowded Season Navigator
  Item {
    width: parent.width
    height: Style.space(22)

    Row {
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(6)

      Text {
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        text: "STATISTICS"
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.5
        color: Qt.darker(statsTab.fg, 1.4)
        font.family: statsTab.fontFam
      }

      Text {
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        visible: !!(root && root.playerStatsLoading)
        text: "· Loading…"
        font.pixelSize: Style.font.caption - 1
        color: statsTab.accentColor
        font.family: statsTab.fontFam
      }
    }

    Row {
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(5)
      visible: !statsTab.isCareer && !!(statsTab.profile && statsTab.profile.availableSeasons && statsTab.profile.availableSeasons.length > 0)

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: "Older season"
        height: Style.space(20)
        fontSize: Style.font.caption - 1
        horizontalPadding: Style.space(6)
        verticalPadding: 0
        text: "‹"
        visible: !(root && root.searchPlayerStatsTab === "club" && statsTab.profile && statsTab.profile.clubFilterId && statsTab.profile.clubFilterId !== "all")
        enabled: !!(statsTab.profile && statsTab.profile.availableSeasons && ((statsTab.profile.selectedSeasonIndex || 0) < (statsTab.profile.availableSeasons.length - 1)))
        opacity: enabled ? 1.0 : 0.35
        fontFamily: statsTab.fontFam
        foreground: statsTab.fg
        accent: statsTab.fg
        onClicked: { animState.trigger(); if (root) root.changePlayerSeason(1) }
      }

      Text {
        textFormat: Text.PlainText
        anchors.verticalCenter: parent.verticalCenter
        text: {
          var p = statsTab.profile
          if (!p || !root) return ""
          if (root.searchPlayerStatsTab === "club" && p.clubFilterId && p.clubFilterId !== "all") {
            return root.clubFilterLabel(p.clubFilterId)
          }
          if (!p.availableSeasons || p.availableSeasons.length === 0) return ""
          var sIdx = p.selectedSeasonIndex || 0
          var s = p.availableSeasons[sIdx]
          return s ? (s.seasonYear || String(s.year)) : ""
        }
        font.pixelSize: Style.font.caption
        font.bold: true
        color: statsTab.accentColor
        font.family: statsTab.fontFam
      }

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: "Newer season"
        height: Style.space(20)
        fontSize: Style.font.caption - 1
        horizontalPadding: Style.space(6)
        verticalPadding: 0
        text: "›"
        visible: !(root && root.searchPlayerStatsTab === "club" && statsTab.profile && statsTab.profile.clubFilterId && statsTab.profile.clubFilterId !== "all")
        enabled: !!(statsTab.profile && (statsTab.profile.selectedSeasonIndex || 0) > 0)
        opacity: enabled ? 1.0 : 0.35
        fontFamily: statsTab.fontFam
        foreground: statsTab.fg
        accent: statsTab.fg
        onClicked: { animState.trigger(); if (root) root.changePlayerSeason(-1) }
      }
    }
  }

  // Row 2: Full-width Scope Filter Strip
  Flickable {
    width: parent.width
    height: Style.space(24)
    contentWidth: filterRow.implicitWidth
    contentHeight: height
    flickableDirection: Flickable.HorizontalFlick
    boundsBehavior: Flickable.StopAtBounds
    clip: true

    Row {
      id: filterRow
      spacing: Style.space(4)

      Repeater {
        model: [
          { key: "all", label: "All" },
          { key: "club", label: "Club" },
          { key: "country", label: "Country" },
          { key: "tournament", label: "Competition" },
          { key: "career", label: "Career" }
        ]
        delegate: Button {
          required property var modelData
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: modelData.label
          height: Style.space(22)
          fontSize: Style.font.caption - 1
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          text: modelData.label
          selected: !!(root && root.searchPlayerStatsTab === modelData.key)
          fontFamily: statsTab.fontFam
          foreground: statsTab.fg
          accent: statsTab.fg
          onClicked: {
            if (!root) return
            animState.trigger()
            root.setPlayerStatsTab(modelData.key)
            if (modelData.key === "club" && statsTab.profile && statsTab.profile.clubFilterId && statsTab.profile.clubFilterId !== "all") {
              root.selectClubFilter(statsTab.profile.clubFilterId)
            }
          }
        }
      }
    }
  }

  // Club selector strip
  Flickable {
    width: parent.width
    height: Style.space(24)
    visible: !!(root && root.searchPlayerStatsTab === "club")
    contentWidth: clubSelectorRow.implicitWidth
    contentHeight: height
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.HorizontalFlick
    clip: true

    Row {
      id: clubSelectorRow
      spacing: Style.space(4)

      Button {
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: "Current Season"
        height: Style.space(22)
        fontSize: Style.font.caption - 1
        horizontalPadding: Style.space(8)
        verticalPadding: 0
        text: "Current Season"
        selected: !statsTab.profile || !statsTab.profile.clubFilterId || statsTab.profile.clubFilterId === "all"
        fontFamily: statsTab.fontFam
        foreground: statsTab.fg
        accent: statsTab.fg
        onClicked: { animState.trigger(); if (root) root.selectClubFilter("all") }
      }

      Repeater {
        model: statsTab.visible && root && root.searchPlayerStatsTab === "club" ? root.playerClubOptions().slice(0, 40) : []
        delegate: Button {
          required property var modelData
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          height: Style.space(22)
          fontSize: Style.font.caption - 1
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          text: (modelData.name || ("Club " + modelData.teamId)) + (modelData.years ? (" (" + modelData.years + ")") : "")
          selected: !!(statsTab.profile && String(statsTab.profile.clubFilterId) === String(modelData.teamId))
          fontFamily: statsTab.fontFam
          foreground: statsTab.fg
          accent: statsTab.fg
          onClicked: { animState.trigger(); if (root) root.selectClubFilter(modelData.teamId) }
        }
      }
    }
  }

  // Tournament selector strip
  Flickable {
    width: parent.width
    height: Style.space(24)
    visible: !!(root && root.searchPlayerStatsTab === "tournament" && statsTab.seasonComps.length > 0)
    contentWidth: tournamentSelectorRow.implicitWidth
    contentHeight: height
    boundsBehavior: Flickable.StopAtBounds
    flickableDirection: Flickable.HorizontalFlick
    clip: true

    Row {
      id: tournamentSelectorRow
      spacing: Style.space(4)

      Repeater {
        objectName: "playerCompetitionButtons"
        model: statsTab.visible && root && root.searchPlayerStatsTab === "tournament" ? statsTab.seasonComps.slice(0, 16) : []
        delegate: Button {
          required property var modelData
          required property int index
          focusable: true
          Accessible.role: Accessible.Button
          Accessible.name: text
          height: Style.space(22)
          fontSize: Style.font.caption - 1
          horizontalPadding: Style.space(8)
          verticalPadding: 0
          text: modelData.shortName || modelData.leagueName || modelData.league
          selected: !!(statsTab.profile && (statsTab.profile.selectedCompIndex || 0) === index)
          fontFamily: statsTab.fontFam
          foreground: statsTab.fg
          accent: statsTab.fg
          onClicked: { animState.trigger(); if (root) root.selectPlayerTournament(index) }
        }
      }
    }
  }

  Text {
    visible: !!(root && root.searchPlayerStatsTab === "tournament" && statsTab.seasonComps.length === 0)
    textFormat: Text.PlainText
    text: "No tournament data for this season"
    font.pixelSize: Style.font.caption - 1
    color: Qt.darker(statsTab.fg, 1.5)
    font.family: statsTab.fontFam
  }

  // Stats Content
  Column {
    width: parent.width
    spacing: Style.space(12)
    opacity: (root && root.playerStatsLoading) ? animState.pulseOpacity : animState.transitionOpacity
    Behavior on opacity { NumberAnimation { duration: root && root.reducedMotion ? 0 : 140 } }

    Row {
      width: parent.width
      spacing: Style.space(6)

      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        heroMetric: true
        label: "APPS"
        value: statsTab.isCareer
          ? ((statsTab.profile && statsTab.profile.careerAppearances && statsTab.profile.careerAppearances !== "") ? String(statsTab.profile.careerAppearances) : "—")
          : ((statsTab.profile && statsTab.profile.seasonAppearances !== undefined && statsTab.profile.seasonAppearances !== "") ? String(statsTab.profile.seasonAppearances) : "0")
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        heroMetric: true
        label: "GOALS"
        value: statsTab.isCareer
          ? ((statsTab.profile && statsTab.profile.careerGoals && statsTab.profile.careerGoals !== "") ? String(statsTab.profile.careerGoals) : "—")
          : ((statsTab.profile && statsTab.profile.seasonGoals !== undefined && statsTab.profile.seasonGoals !== "") ? String(statsTab.profile.seasonGoals) : "0")
        foreground: statsTab.fg
        valueColor: statsTab.accentColor
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        heroMetric: true
        label: "ASSISTS"
        value: statsTab.isCareer
          ? ((statsTab.profile && statsTab.profile.careerAssists && statsTab.profile.careerAssists !== "") ? String(statsTab.profile.careerAssists) : "—")
          : ((statsTab.profile && statsTab.profile.seasonAssists !== undefined && statsTab.profile.seasonAssists !== "") ? String(statsTab.profile.seasonAssists) : "0")
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        heroMetric: true
        label: statsTab.stat4.label
        value: statsTab.stat4.value !== "" ? statsTab.stat4.value : "—"
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
    }

    // Per-90 Rates Row (symmetric 4-column breakdown when minutes >= 45)
    Row {
      width: parent.width
      spacing: Style.space(6)
      visible: !statsTab.isCareer && !!(statsTab.profile && parseFloat(statsTab.profile.seasonMinutes || "0") >= 45)

      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        label: statsTab.isGk ? "SAVES/90" : "GOALS/90"
        value: statsTab.per90(statsTab.isGk ? (statsTab.profile ? statsTab.profile.seasonSaves : "0") : (statsTab.profile ? statsTab.profile.seasonGoals : "0"))
        valueColor: statsTab.accentColor
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        label: statsTab.isGk ? "CONC/90" : "ASSISTS/90"
        value: statsTab.per90(statsTab.isGk ? (statsTab.profile ? statsTab.profile.seasonGoalsConceded : "0") : (statsTab.profile ? statsTab.profile.seasonAssists : "0"))
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        label: statsTab.isGk ? "PK SAVED" : "G+A/90"
        value: statsTab.isGk
          ? ((statsTab.profile && statsTab.profile.seasonPenaltySaves) ? String(statsTab.profile.seasonPenaltySaves) : "0")
          : statsTab.per90(String((parseFloat(statsTab.profile ? statsTab.profile.seasonGoals : "0") || 0) + (parseFloat(statsTab.profile ? statsTab.profile.seasonAssists : "0") || 0)))
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(18)) / 4
        label: "MIN/APP"
        value: (statsTab.profile && statsTab.profile.seasonMinPerApp) ? String(statsTab.profile.seasonMinPerApp) : "—"
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }
    }

    Rectangle { width: parent.width; height: 1; color: Util.alpha(statsTab.fg, 0.08) }

    Column {
      width: parent.width
      spacing: Style.space(8)

      FutSectionHeader {
        title: statsTab.isGk ? "GOALKEEPING" : "EFFICIENCY & CREATION"
        foreground: statsTab.fg
        fontFamily: statsTab.fontFam
      }

      Row {
        width: parent.width
        spacing: Style.space(6)

        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: statsTab.isGk ? "SAVE %" : "CONVERSION"
          value: statsTab.isGk
            ? ((statsTab.profile && statsTab.profile.seasonSavePct) ? String(statsTab.profile.seasonSavePct) : "—")
            : ((statsTab.profile && statsTab.profile.goalConversionRate) ? String(statsTab.profile.goalConversionRate) : "—")
          valueColor: statsTab.accentColor
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: statsTab.isGk ? "CLEAN SH." : "SHOT ACC."
          value: statsTab.isGk
            ? (statsTab.isCareer
              ? ((statsTab.profile && statsTab.profile.careerCleanSheets && statsTab.profile.careerCleanSheets !== "") ? String(statsTab.profile.careerCleanSheets) : "—")
              : ((statsTab.profile && statsTab.profile.seasonCleanSheets !== undefined && statsTab.profile.seasonCleanSheets !== "") ? String(statsTab.profile.seasonCleanSheets) : "0"))
            : ((statsTab.profile && statsTab.profile.shotAccuracy) ? String(statsTab.profile.shotAccuracy) : "—")
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: statsTab.isGk ? "SHOTS FACED" : "LONG BALLS"
          value: statsTab.isGk
            ? ((statsTab.profile && statsTab.profile.seasonShotsFaced) ? String(statsTab.profile.seasonShotsFaced) : "0")
            : ((statsTab.profile && statsTab.profile.longBalls) ? String(statsTab.profile.longBalls) : "—")
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: statsTab.isGk ? "CONCEDED" : "KEY PASSES"
          value: statsTab.isGk
            ? ((statsTab.profile && statsTab.profile.seasonGoalsConceded) ? String(statsTab.profile.seasonGoalsConceded) : "0")
            : ((statsTab.profile && statsTab.profile.keyPasses) ? String(statsTab.profile.keyPasses) : "—")
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
      }
    }

    Rectangle { width: parent.width; height: 1; color: Util.alpha(statsTab.fg, 0.08) }

    Column {
      width: parent.width
      spacing: Style.space(8)

      FutSectionHeader {
        title: "DISCIPLINE & WORKLOAD"
        trailing: (statsTab.profile && statsTab.profile.seasonMinutes && statsTab.profile.seasonMinutes !== "0")
          ? (statsTab.profile.seasonMinutes + " mins played")
          : ""
        foreground: statsTab.fg
        trailingColor: Qt.darker(statsTab.fg, 1.4)
        fontFamily: statsTab.fontFam
      }

      Row {
        width: parent.width
        spacing: Style.space(6)

        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: "YELLOWS"
          value: (statsTab.profile && statsTab.profile.seasonYellowCards) ? String(statsTab.profile.seasonYellowCards) : "0"
          valueColor: "#eab308"
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: "REDS"
          value: (statsTab.profile && statsTab.profile.seasonRedCards) ? String(statsTab.profile.seasonRedCards) : "0"
          valueColor: "#ef4444"
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: "FOULS C/S"
          value: (statsTab.profile && statsTab.profile.seasonFouls) ? String(statsTab.profile.seasonFouls) : "—"
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(18)) / 4
          label: "SUBS IN/OUT"
          value: (statsTab.profile && (statsTab.profile.seasonSubIns !== "" || statsTab.profile.seasonSubOuts !== ""))
            ? ((statsTab.profile.seasonSubIns || "0") + " / " + (statsTab.profile.seasonSubOuts || "0"))
            : "—"
          foreground: statsTab.fg
          fontFamily: statsTab.fontFam
        }
      }
    }
  }
}
