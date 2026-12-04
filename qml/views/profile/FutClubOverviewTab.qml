import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"

// Ultra-minimalistic open-canvas Club Overview (zero nested boxes, clean dividers).
Column {
  id: overviewTab
  property var root: null
  readonly property var profile: root ? root.selectedClubProfile : null
  readonly property var clubStandingsSlice: root ? root.getClubStandingsSlice() : []
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color accentColor: root ? root.safeClubAccent(profile && profile.color ? profile.color : "", root.favoriteTeamAccent) : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family
  readonly property var recentFormResults: profile && typeof profile.form === "string" ? profile.form.slice(-5).split("") : []

  function formattedGoalDiff(val) {
    if (val === undefined || val === null || val === "") return "0"
    var s = String(val).trim()
    var n = parseFloat(s)
    if (!isFinite(n)) return s
    return n > 0 && !s.startsWith("+") ? ("+" + s) : s
  }

  width: parent ? parent.width : 0
  spacing: Style.space(12)

  // Standings & Mini Table
  Column {
    width: parent.width
    spacing: Style.space(8)
    visible: !!(overviewTab.profile && (overviewTab.profile.points !== "" || overviewTab.profile.record !== "" || overviewTab.profile.form !== ""))

    Item {
      width: parent.width
      height: Style.space(18)

      Row {
        anchors.left: parent.left
        anchors.verticalCenter: parent.verticalCenter
        spacing: Style.space(8)
        width: parent.width * 0.5

        Text {
          textFormat: Text.PlainText
          anchors.verticalCenter: parent.verticalCenter
          text: (overviewTab.profile && overviewTab.profile.leagueSlug && root) ? (root.leagueLabel(overviewTab.profile.leagueSlug).toUpperCase() + " STANDINGS") : "STANDINGS"
          font.pixelSize: Style.font.caption - 1
          font.bold: true
          font.letterSpacing: 0.5
          color: Qt.darker(overviewTab.fg, 1.45)
          font.family: overviewTab.fontFam
          elide: Text.ElideRight
          width: Math.min(implicitWidth, parent.width - Style.space(44))
        }

        FutActionArea {
          id: miniTableToggleArea
          anchors.verticalCenter: parent.verticalCenter
          width: miniTableToggleTxt.implicitWidth + Style.space(6)
          height: Style.space(16)
          cursorShape: Qt.PointingHandCursor
          hoverEnabled: true
          visible: overviewTab.clubStandingsSlice.length > 0
          actionLabel: (root && root.clubStandingsExpanded) ? "Hide standings slice" : "Show standings slice"
          onActivated: if (root) root.clubStandingsExpanded = !root.clubStandingsExpanded

          Text {
            id: miniTableToggleTxt
            textFormat: Text.PlainText
            anchors.centerIn: parent
            text: (root && root.clubStandingsExpanded) ? "Hide" : "Table"
            font.pixelSize: Style.font.caption - 1
            font.bold: true
            color: miniTableToggleArea.containsMouse ? overviewTab.accentColor : Qt.darker(overviewTab.fg, 1.5)
            font.family: overviewTab.fontFam
          }
        }
      }

      Text {
        textFormat: Text.PlainText
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        text: {
          var p = overviewTab.profile
          if (!p) return ""
          var parts = []
          if (p.gamesPlayed) parts.push(p.gamesPlayed + " GP")
          if (p.rankChange && p.rankChange !== "0") parts.push(p.rankChange)
          if (p.deductions) parts.push(p.deductions)
          return parts.join(" · ")
        }
        font.pixelSize: Style.font.caption - 1
        font.bold: true
        color: overviewTab.accentColor
        font.family: overviewTab.fontFam
        elide: Text.ElideRight
        width: parent.width * 0.48
        horizontalAlignment: Text.AlignRight
      }
    }

    Row {
      width: parent.width
      spacing: Style.space(4)

      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        heroMetric: true
        label: "PTS"
        value: (overviewTab.profile && overviewTab.profile.points !== undefined && overviewTab.profile.points !== "") ? String(overviewTab.profile.points) : "0"
        valueColor: overviewTab.accentColor
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        label: "W"
        value: (overviewTab.profile && overviewTab.profile.wins !== undefined && overviewTab.profile.wins !== "") ? String(overviewTab.profile.wins) : "0"
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        label: "D"
        value: (overviewTab.profile && overviewTab.profile.ties !== undefined && overviewTab.profile.ties !== "") ? String(overviewTab.profile.ties) : "0"
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        label: "L"
        value: (overviewTab.profile && overviewTab.profile.losses !== undefined && overviewTab.profile.losses !== "") ? String(overviewTab.profile.losses) : "0"
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        label: "DIFF"
        value: (overviewTab.profile && overviewTab.profile.diff !== undefined && overviewTab.profile.diff !== "") ? overviewTab.formattedGoalDiff(overviewTab.profile.diff) : "0"
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
      FutMetricCell {
        width: (parent.width - Style.space(20)) / 6
        label: "GF:GA"
        value: (overviewTab.profile && overviewTab.profile.goalsFor !== undefined && overviewTab.profile.goalsAgainst !== undefined && overviewTab.profile.goalsFor !== "") ? (overviewTab.profile.goalsFor + ":" + overviewTab.profile.goalsAgainst) : "—"
        foreground: overviewTab.fg
        fontFamily: overviewTab.fontFam
      }
    }

    // Mini Table
    Column {
      width: parent.width
      spacing: Style.space(2)
      visible: !!(root && root.clubStandingsExpanded && overviewTab.clubStandingsSlice.length > 0)

      Row {
        width: parent.width
        height: Style.space(16)
        Text { textFormat: Text.PlainText; width: Style.space(22); text: "#"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam }
        Text { textFormat: Text.PlainText; width: parent.width - Style.space(128); text: "Club"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam }
        Text { textFormat: Text.PlainText; width: Style.space(24); text: "GP"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignHCenter }
        Text { textFormat: Text.PlainText; width: Style.space(38); text: "W-D-L"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignHCenter }
        Text { textFormat: Text.PlainText; width: Style.space(22); text: "GD"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignRight }
        Text { textFormat: Text.PlainText; width: Style.space(22); text: "PTS"; font.pixelSize: Style.font.caption - 1; font.bold: true; color: Qt.darker(overviewTab.fg, 1.7); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignRight }
      }

      Repeater {
        model: (overviewTab.visible && root && root.clubStandingsExpanded) ? overviewTab.clubStandingsSlice : []
        delegate: Rectangle {
          id: miniTableRowRect
          required property var modelData
          width: parent.width
          height: Style.space(24)
          radius: Style.space(4)
          readonly property bool isSelectedClub: !!(overviewTab.profile && (String(modelData.id) === String(overviewTab.profile.id) || (modelData.name && overviewTab.profile.displayName && modelData.name.toLowerCase() === overviewTab.profile.displayName.toLowerCase())))
          color: isSelectedClub ? Util.alpha(overviewTab.accentColor, 0.12) : (miniTableRowMouse.containsMouse ? Util.alpha(overviewTab.fg, 0.05) : "transparent")
          Behavior on color { ColorAnimation { duration: (root && root.reducedMotion) ? 0 : 100 } }

          Rectangle {
            anchors.left: parent.left
            anchors.top: parent.top
            anchors.bottom: parent.bottom
            width: 2
            readonly property string zClr: root ? root.standingsZoneColor(modelData) : ""
            color: zClr !== "" ? zClr : "transparent"
          }

          FutActionArea {
            id: miniTableRowMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: !miniTableRowRect.isSelectedClub ? Qt.PointingHandCursor : Qt.ArrowCursor
            actionLabel: "Open club profile"
            onActivated: {
              if (root && !miniTableRowRect.isSelectedClub && modelData.id) {
                root.openClubSearchDetail({
                  id: modelData.id,
                  displayName: modelData.name,
                  image: modelData.logo,
                  leagueSlug: overviewTab.profile ? overviewTab.profile.leagueSlug : ""
                })
              }
            }
          }

          Row {
            anchors.fill: parent
            anchors.leftMargin: Style.space(6)
            anchors.rightMargin: Style.space(4)

            Text { textFormat: Text.PlainText; width: Style.space(16); anchors.verticalCenter: parent.verticalCenter; text: String(modelData.rank || ""); font.pixelSize: Style.font.caption - 1; font.bold: true; color: miniTableRowRect.isSelectedClub ? overviewTab.accentColor : Qt.darker(overviewTab.fg, 1.5); font.family: overviewTab.fontFam }
            Row {
              width: parent.width - Style.space(122)
              height: parent.height
              spacing: Style.space(5)
              clip: true
              FutRemoteImage { anchors.verticalCenter: parent.verticalCenter; width: Style.space(14); height: width; remoteSource: modelData.logo || ""; fillMode: Image.PreserveAspectFit; mipmap: true; smooth: true }
              Text { textFormat: Text.PlainText; anchors.verticalCenter: parent.verticalCenter; width: Math.max(0, parent.width - Style.space(19)); text: modelData.name || ""; font.pixelSize: Style.font.caption - 1; font.bold: miniTableRowRect.isSelectedClub; color: miniTableRowRect.isSelectedClub ? overviewTab.accentColor : overviewTab.fg; font.family: overviewTab.fontFam; elide: Text.ElideRight }
            }
            Text { textFormat: Text.PlainText; width: Style.space(24); anchors.verticalCenter: parent.verticalCenter; text: String(modelData.gamesPlayed || "0"); font.pixelSize: Style.font.caption - 1; color: Qt.darker(overviewTab.fg, 1.45); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignHCenter }
            Text { textFormat: Text.PlainText; width: Style.space(38); anchors.verticalCenter: parent.verticalCenter; text: (modelData.wins || "0") + "-" + (modelData.ties || "0") + "-" + (modelData.losses || "0"); font.pixelSize: Style.font.caption - 1; color: Qt.darker(overviewTab.fg, 1.45); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignHCenter }
            Text { textFormat: Text.PlainText; width: Style.space(22); anchors.verticalCenter: parent.verticalCenter; text: overviewTab.formattedGoalDiff(modelData.diff || "0"); font.pixelSize: Style.font.caption - 1; color: Qt.darker(overviewTab.fg, 1.45); font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignRight }
            Text { textFormat: Text.PlainText; width: Style.space(22); anchors.verticalCenter: parent.verticalCenter; text: String(modelData.points || "0"); font.pixelSize: Style.font.caption; font.bold: true; color: miniTableRowRect.isSelectedClub ? overviewTab.accentColor : overviewTab.fg; font.family: overviewTab.fontFam; horizontalAlignment: Text.AlignRight }
          }
        }
      }
    }

    // Form & Home/Away Splits
    Column {
      width: parent.width
      spacing: Style.space(8)
      visible: !!(overviewTab.profile && (overviewTab.profile.form || overviewTab.profile.homeRecord || overviewTab.profile.awayRecord || overviewTab.profile.streak))

      Rectangle { width: parent.width; height: 1; color: Util.alpha(overviewTab.fg, 0.08) }

      Item {
        width: parent.width
        height: Math.max(formRow.implicitHeight, streakText.implicitHeight, Style.space(18))
        visible: !!(overviewTab.profile && (overviewTab.profile.form || overviewTab.profile.streak))

        Row {
          id: formRow
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(5)
          visible: !!(overviewTab.profile && overviewTab.profile.form)

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: "FORM"
            font.pixelSize: Style.font.caption - 1
            font.bold: true
            font.letterSpacing: 0.4
            color: Qt.darker(overviewTab.fg, 1.55)
            font.family: overviewTab.fontFam
          }

          Row {
            anchors.verticalCenter: parent.verticalCenter
            spacing: Style.space(3)

            Repeater {
              model: overviewTab.visible ? overviewTab.recentFormResults : []
              delegate: Rectangle {
                required property var modelData
                readonly property string code: String(modelData).toUpperCase()
                anchors.verticalCenter: parent.verticalCenter
                width: Style.space(18)
                height: width
                radius: Style.space(4)
                color: code === "W" ? Util.alpha("#22c55e", 0.16) : (code === "L" ? Util.alpha("#ef4444", 0.16) : Util.alpha(overviewTab.fg, 0.08))
                Text {
                  textFormat: Text.PlainText
                  anchors.centerIn: parent
                  text: parent.code
                  font.bold: true
                  font.pixelSize: Style.font.caption - 1
                  font.family: overviewTab.fontFam
                  color: parent.code === "W" ? "#4ade80" : (parent.code === "L" ? "#f87171" : Qt.darker(overviewTab.fg, 1.35))
                }
              }
            }
          }
        }

        Text {
          id: streakText
          textFormat: Text.PlainText
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          visible: !!(overviewTab.profile && overviewTab.profile.streak)
          text: (overviewTab.profile && overviewTab.profile.streak) ? ("Streak: " + overviewTab.profile.streak) : ""
          font.pixelSize: Style.font.caption - 1
          font.bold: true
          color: (overviewTab.profile && overviewTab.profile.streak && overviewTab.profile.streak.indexOf("W") !== -1) ? "#4ade80" : ((overviewTab.profile && overviewTab.profile.streak && overviewTab.profile.streak.indexOf("L") !== -1) ? "#f87171" : overviewTab.accentColor)
          font.family: overviewTab.fontFam
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(6)
        visible: !!(overviewTab.profile && (overviewTab.profile.homeRecord || overviewTab.profile.awayRecord))

        FutMetricCell {
          width: (parent.width - Style.space(12)) / 3
          label: "HOME"
          value: (overviewTab.profile && overviewTab.profile.homeRecord) ? String(overviewTab.profile.homeRecord) : "—"
          foreground: overviewTab.fg
          fontFamily: overviewTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(12)) / 3
          label: "AWAY"
          value: (overviewTab.profile && overviewTab.profile.awayRecord) ? String(overviewTab.profile.awayRecord) : "—"
          foreground: overviewTab.fg
          fontFamily: overviewTab.fontFam
        }
        FutMetricCell {
          width: (parent.width - Style.space(12)) / 3
          label: "PPG"
          value: (overviewTab.profile && overviewTab.profile.ppg) ? String(overviewTab.profile.ppg) : "—"
          valueColor: overviewTab.accentColor
          foreground: overviewTab.fg
          fontFamily: overviewTab.fontFam
        }
      }
    }
  }

  // Season Leaders
  Column {
    width: parent.width
    spacing: Style.space(8)
    visible: !!(overviewTab.profile && (overviewTab.profile.topScorer || overviewTab.profile.topAssister || overviewTab.profile.topCarder))

    Rectangle { width: parent.width; height: 1; color: Util.alpha(overviewTab.fg, 0.08) }
    FutSectionHeader { title: "SEASON LEADERS"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }

    Row {
      width: parent.width
      spacing: Style.space(6)

      Repeater {
        model: {
          var p = overviewTab.profile
          if (!overviewTab.visible || !p) return []
          return [
            { title: "SCORER", value: p.topScorer || "", id: p.topScorerId || "", clr: overviewTab.accentColor },
            { title: "ASSISTER", value: p.topAssister || "", id: p.topAssisterId || "", clr: overviewTab.fg },
            { title: "CARDS", value: p.topCarder || "", id: p.topCarderId || "", clr: "#eab308" }
          ].filter(function(item) { return item.value !== "" })
        }
        delegate: Item {
          required property var modelData
          width: Math.max(Style.space(64), (parent.width - Style.space(12)) / 3)
          height: leaderCol.implicitHeight + Style.space(4)

          Rectangle {
            anchors.fill: parent
            radius: Style.space(4)
            color: leaderMouse.containsMouse && modelData.id !== "" ? Util.alpha(overviewTab.accentColor, 0.1) : "transparent"
          }

          Column {
            id: leaderCol
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.margins: Style.space(2)
            spacing: Style.space(2)
            Text { textFormat: Text.PlainText; text: modelData.title + (modelData.id !== "" ? " ›" : ""); font.pixelSize: Style.font.caption - 2; font.bold: true; color: Qt.darker(overviewTab.fg, 1.55); font.family: overviewTab.fontFam }
            Text { textFormat: Text.PlainText; width: parent.width; text: modelData.value; font.pixelSize: Style.font.caption; font.bold: true; color: leaderMouse.containsMouse && modelData.id !== "" ? overviewTab.accentColor : modelData.clr; font.family: overviewTab.fontFam; wrapMode: Text.Wrap }
          }

          FutActionArea {
            id: leaderMouse
            anchors.fill: parent
            hoverEnabled: true
            enabled: modelData.id !== ""
            cursorShape: enabled ? Qt.PointingHandCursor : Qt.ArrowCursor
            actionLabel: "Open player profile"
            onActivated: {
              if (root && overviewTab.profile && modelData.id !== "") {
                root.openPlayerSearchDetail({
                  id: modelData.id,
                  displayName: String(modelData.value).split(" (")[0],
                  leagueSlug: overviewTab.profile.leagueSlug
                })
              }
            }
          }
        }
      }
    }
  }

  // Team Performance & Discipline
  Column {
    width: parent.width
    spacing: Style.space(10)
    visible: !!(overviewTab.profile && (overviewTab.profile.possession || overviewTab.profile.shotsPerGame || overviewTab.profile.expectedGoals || overviewTab.profile.yellowCards !== undefined))

    Rectangle { width: parent.width; height: 1; color: Util.alpha(overviewTab.fg, 0.08) }
    FutSectionHeader { title: "TEAM METRICS"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }

    Row {
      width: parent.width
      spacing: Style.space(6)
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "POSS."; value: (overviewTab.profile && overviewTab.profile.possession) ? String(overviewTab.profile.possession) : "—"; valueColor: overviewTab.accentColor; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "SHOTS/G"; value: (overviewTab.profile && overviewTab.profile.shotsPerGame) ? String(overviewTab.profile.shotsPerGame) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "SOT"; value: (overviewTab.profile && overviewTab.profile.shotsOnTarget) ? String(overviewTab.profile.shotsOnTarget) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "CONV %"; value: (overviewTab.profile && overviewTab.profile.goalConversion) ? String(overviewTab.profile.goalConversion) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
    }

    Row {
      width: parent.width
      spacing: Style.space(6)
      visible: !!(overviewTab.profile && (overviewTab.profile.expectedGoals || overviewTab.profile.expectedGoalsAgainst || overviewTab.profile.bigChances || overviewTab.profile.passPct))
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "xG"; value: (overviewTab.profile && overviewTab.profile.expectedGoals) ? String(overviewTab.profile.expectedGoals) : "—"; valueColor: overviewTab.accentColor; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "xGA"; value: (overviewTab.profile && overviewTab.profile.expectedGoalsAgainst) ? String(overviewTab.profile.expectedGoalsAgainst) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "CHANCES"; value: (overviewTab.profile && overviewTab.profile.bigChances) ? String(overviewTab.profile.bigChances) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "PASS ACC."; value: (overviewTab.profile && overviewTab.profile.passPct) ? String(overviewTab.profile.passPct) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
    }

    Row {
      width: parent.width
      spacing: Style.space(6)
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "CLEAN SH."; value: (overviewTab.profile && overviewTab.profile.cleanSheets) ? String(overviewTab.profile.cleanSheets) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "TACKLES"; value: (overviewTab.profile && overviewTab.profile.tackles) ? String(overviewTab.profile.tackles) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "DUELS %"; value: (overviewTab.profile && overviewTab.profile.duelWinPct) ? String(overviewTab.profile.duelWinPct) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(18)) / 4; label: "FAIR-PLAY"; value: (overviewTab.profile && overviewTab.profile.disciplinaryPoints !== undefined && overviewTab.profile.disciplinaryPoints !== "") ? String(overviewTab.profile.disciplinaryPoints) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
    }

    Row {
      width: parent.width
      spacing: Style.space(6)
      visible: !!(overviewTab.profile && (overviewTab.profile.yellowCards !== undefined || overviewTab.profile.redCards !== undefined || overviewTab.profile.foulsCommitted !== undefined))
      FutMetricCell { width: (parent.width - Style.space(12)) / 3; label: "YELLOWS"; value: (overviewTab.profile && overviewTab.profile.yellowCards !== undefined && overviewTab.profile.yellowCards !== "") ? String(overviewTab.profile.yellowCards) : "0"; valueColor: "#eab308"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(12)) / 3; label: "REDS"; value: (overviewTab.profile && overviewTab.profile.redCards !== undefined && overviewTab.profile.redCards !== "") ? String(overviewTab.profile.redCards) : "0"; valueColor: "#ef4444"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
      FutMetricCell { width: (parent.width - Style.space(12)) / 3; label: "FOULS"; value: (overviewTab.profile && overviewTab.profile.foulsCommitted !== undefined && overviewTab.profile.foulsCommitted !== "") ? String(overviewTab.profile.foulsCommitted) : "—"; foreground: overviewTab.fg; fontFamily: overviewTab.fontFam }
    }
  }
}
