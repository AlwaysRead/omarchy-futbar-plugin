import QtQuick
import QtQuick.Controls
import QtQuick.Effects
import Quickshell
import qs.Commons
import qs.Ui
import "../components"

Column {
  id: statsView
  property var root: null
  width: parent ? parent.width : 0
  spacing: Style.space(12)
  FutRequestStatus {
    request: root ? root.statsRequest : null
    error: root ? root.statsError : ""
    hasData: root ? statsView.currentStatsCount > 0 : false
    foreground: root ? root.contentForeground : "#eeeeee"
    fontFamily: root ? root.contentFontFamily : Style.font.family
    onRetryRequested: if (root) { root.loadStats(true) }
  }

  visible: root ? (root.showStats && !root.showMatchDetail && !root.showTrending) : false

  component LoadingOverlay: FutLoadingOverlay { root: statsView.root }
  readonly property int currentStatsCount: root ? (root.statsCategory === "goals" ? root.statsGoals.length : (root.statsCategory === "assists" ? root.statsAssists.length : (root.statsCategory === "yellow" ? root.statsYellow.length : (root.statsCategory === "red" ? root.statsRed.length : (root.statsSaves ? root.statsSaves.length : 0))))) : 0

        Item {
          width: parent.width
          height: Math.max(Style.space(260), statsInnerCol.implicitHeight)

          Column {
            id: statsInnerCol
            width: parent.width
            spacing: Style.space(12)
            opacity: (root.statsLoading && statsView.currentStatsCount === 0) ? 0.15 : (root.statsLoading ? 0.85 : 1.0)
            Behavior on opacity { NumberAnimation { duration: 180 } }

            Row {
              width: parent.width
              spacing: Style.space(8)

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: prevStatsSeasonButton
            width: Style.space(22)
            height: Style.space(22)
            iconText: ""
            tooltipText: "Older season"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            iconSize: Style.font.caption
            horizontalPadding: 0
            verticalPadding: 0
            onClicked: {
              root.statsSeasonOffset++
              root.loadStats(true)
            }
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: statsSeasonChip
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(52)
            height: Style.space(22)
            text: root.seasonChipLabel(root.statsSeasonOffset)
            tooltipText: "Stats season"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: 0
            verticalPadding: 0
            onClicked: {
              root.statsSeasonOffset = 0
              root.loadStats(true)
            }
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: nextStatsSeasonButton
            width: Style.space(22)
            height: Style.space(22)
            iconText: ""
            tooltipText: "Newer season"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            iconSize: Style.font.caption
            horizontalPadding: 0
            verticalPadding: 0
            enabled: root.statsSeasonOffset > 0
            opacity: enabled ? 1 : 0.35
            onClicked: {
              root.statsSeasonOffset--
              root.loadStats(true)
            }
          }
        }

        Flow {
          width: parent.width
          spacing: Style.space(6)

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: goalsTabButton
            height: Style.space(22)
            text: "Goals"
            tooltipText: "Top goal scorers"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: Style.space(10)
            verticalPadding: 0
            selected: root.statsCategory === "goals"
            onClicked: root.statsCategory = "goals"
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: assistsTabButton
            height: Style.space(22)
            text: "Assists"
            tooltipText: "Top assists leaders"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: Style.space(10)
            verticalPadding: 0
            selected: root.statsCategory === "assists"
            onClicked: root.statsCategory = "assists"
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: yellowTabButton
            height: Style.space(22)
            text: "Yellow Cards"
            tooltipText: "Yellow cards leaders"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: Style.space(10)
            verticalPadding: 0
            selected: root.statsCategory === "yellow"
            onClicked: root.statsCategory = "yellow"
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: redTabButton
            height: Style.space(22)
            text: "Red Cards"
            tooltipText: "Red cards leaders"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: Style.space(10)
            verticalPadding: 0
            selected: root.statsCategory === "red"
            onClicked: root.statsCategory = "red"
          }

          Button {
            focusable: true
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"

            id: savesTabButton
            height: Style.space(22)
            text: "Saves"
            tooltipText: "Top goalkeepers by saves"
            fontFamily: root.contentFontFamily
            foreground: root.contentForeground
            accent: root.contentForeground
            fontSize: Style.font.caption
            horizontalPadding: Style.space(10)
            verticalPadding: 0
            selected: root.statsCategory === "saves"
            onClicked: root.statsCategory = "saves"
          }
        }

        Text {
          textFormat: Text.PlainText
          width: parent.width
          opacity: root.statsLoading ? 0.4 + 0.6 * root._pulse : 1.0
          text: root.statsLoading ? "Fetching statistics…"
            : (root.statsError !== "" ? root.statsError
            : (statsView.currentStatsCount === 0 ? "No stats available" : ""))
          color: Qt.darker(root.contentForeground, 1.5)
          font.family: root.contentFontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
          visible: text !== ""
        }

        Column {
          width: parent.width
          spacing: 0
          visible: statsView.currentStatsCount > 0

          Row {
            width: parent.width
            height: Style.space(26)

            Text {
              textFormat: Text.PlainText
              width: Style.space(20)
              height: parent.height
              text: "#"
              color: Qt.darker(root.contentForeground, 1.6)
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              horizontalAlignment: Text.AlignRight
              verticalAlignment: Text.AlignVCenter
            }
            Item { width: Style.space(8); height: 1 }
            Item { width: Style.space(20); height: 1 }
            Item { width: Style.space(6); height: 1 }
            Text {
              textFormat: Text.PlainText
              width: parent.width - Style.space(20 + 8 + 20 + 6 + (root.showStatsMatchesColumn ? 48 : 0) + 48)
              height: parent.height
              text: "Player"
              color: Qt.darker(root.contentForeground, 1.6)
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              verticalAlignment: Text.AlignVCenter
            }
            Text {
              textFormat: Text.PlainText
              width: root.showStatsMatchesColumn ? Style.space(48) : 0
              height: parent.height
              text: "Matches"
              color: Qt.darker(root.contentForeground, 1.6)
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
              visible: root.showStatsMatchesColumn
            }
            Text {
              textFormat: Text.PlainText
              width: Style.space(48)
              height: parent.height
              text: root.statsCategory === "goals" ? "Goals" : (root.statsCategory === "assists" ? "Assists" : (root.statsCategory === "yellow" ? "Yellow" : (root.statsCategory === "red" ? "Red" : "Saves")))
              color: root.statsCategory === "yellow" ? "#eab308" : (root.statsCategory === "red" ? "#ef4444" : root.favoriteTeamAccent)
              font.family: root.contentFontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
            }
          }

          Repeater {
            model: (root.statsCategory === "goals" ? root.statsGoals : (root.statsCategory === "assists" ? root.statsAssists : (root.statsCategory === "yellow" ? root.statsYellow : (root.statsCategory === "red" ? root.statsRed : (root.statsSaves || []))))).slice(0, 15)

            delegate: Item {
              id: statRow
              required property var modelData
              readonly property bool canOpenPlayer: !!(root && modelData && modelData.id && String(modelData.id) !== "")
              readonly property color accentTint: root.statsCategory === "yellow" ? "#eab308" : (root.statsCategory === "red" ? "#ef4444" : root.favoriteTeamAccent)
              width: parent ? parent.width : 0
              height: Style.space(32)

              Rectangle {
                anchors.fill: parent
                color: root.contentForeground
                opacity: rowAction.containsMouse && statRow.canOpenPlayer ? 0.08 : (statRow.modelData.rank % 2 === 1 ? 0.03 : 0.0)
                radius: Style.space(4)
                Behavior on opacity { NumberAnimation { duration: 120 } }
              }

              Rectangle {
                visible: statRow.modelData.rank <= 3
                width: 2
                radius: 1
                anchors.left: parent.left
                anchors.top: parent.top
                anchors.bottom: parent.bottom
                anchors.topMargin: Style.space(5)
                anchors.bottomMargin: Style.space(5)
                color: statRow.accentTint
                opacity: statRow.modelData.rank === 1 ? 0.95 : (statRow.modelData.rank === 2 ? 0.65 : 0.4)
              }

              FutActionArea {
                id: rowAction
                anchors.fill: parent
                enabled: statRow.canOpenPlayer
                hoverEnabled: statRow.canOpenPlayer
                cursorShape: statRow.canOpenPlayer ? Qt.PointingHandCursor : Qt.ArrowCursor
                actionLabel: "Open " + String(statRow.modelData.name || "player") + " profile"
                onActivated: if (root && root.openStatsPlayerProfile) root.openStatsPlayerProfile(statRow.modelData)
              }

              Row {
                anchors.fill: parent

                Text {
                  textFormat: Text.PlainText
                  width: Style.space(20)
                  height: parent.height
                  text: statRow.modelData.rank
                  color: statRow.modelData.rank <= 3 ? statRow.accentTint : Qt.darker(root.contentForeground, 1.5)
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: statRow.modelData.rank <= 3
                  horizontalAlignment: Text.AlignRight
                  verticalAlignment: Text.AlignVCenter
                }

                Item { width: Style.space(8); height: 1 }

                FutRemoteImage {
                  anchors.verticalCenter: parent.verticalCenter
                  width: Style.space(20)
                  height: Style.space(20)
                  remoteSource: statRow.modelData.teamLogo
                  fillMode: Image.PreserveAspectFit
                  sourceSize.width: 64
                  sourceSize.height: 64
                  mipmap: true
                  asynchronous: true
                  smooth: true
                  visible: true
                }

                Item { width: Style.space(6); height: 1 }

                Column {
                  width: parent.width - Style.space(20 + 8 + 20 + 6 + (root.showStatsMatchesColumn ? 48 : 0) + 48)
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: 0

                  Text {
                    textFormat: Text.PlainText
                    width: parent.width
                    text: statRow.modelData.name
                    color: root.contentForeground
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.caption
                    font.bold: true
                    elide: Text.ElideRight
                  }

                  Text {
                    textFormat: Text.PlainText
                    width: parent.width
                    text: statRow.modelData.teamName
                    color: Qt.darker(root.contentForeground, 1.6)
                    font.family: root.contentFontFamily
                    font.pixelSize: Style.font.caption
                    elide: Text.ElideRight
                    visible: text !== ""
                  }
                }

                Text {
                  textFormat: Text.PlainText
                  width: root.showStatsMatchesColumn ? Style.space(48) : 0
                  height: parent.height
                  text: statRow.modelData.appearances !== "" ? statRow.modelData.appearances : "—"
                  color: Qt.darker(root.contentForeground, 1.4)
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.caption
                  horizontalAlignment: Text.AlignHCenter
                  verticalAlignment: Text.AlignVCenter
                  visible: root.showStatsMatchesColumn
                }

                Text {
                  textFormat: Text.PlainText
                  width: Style.space(48)
                  height: parent.height
                  text: statRow.modelData.value
                  color: statRow.modelData.rank <= 3 ? statRow.accentTint : root.contentForeground
                  font.family: root.contentFontFamily
                  font.pixelSize: Style.font.bodySmall
                  font.bold: true
                  horizontalAlignment: Text.AlignHCenter
                  verticalAlignment: Text.AlignVCenter
                }
              }
            }
          }
        }
          }

          LoadingOverlay {
            active: root.statsLoading && statsView.currentStatsCount === 0
            text: "Fetching statistics…"
          }
        }
}
