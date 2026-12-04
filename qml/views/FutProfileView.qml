import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../components"
import "../controllers"
import "profile" as ProfileViews

// Minimalistic open-canvas container for Player Profile & Club Profile views.
Column {
  id: profileDedicatedView
  property var root: null
  readonly property int historyPageSize: 20
  property int visibleHistoryCount: historyPageSize
  readonly property var displayedHistoryMatches: playerHistory.matches ? playerHistory.matches.slice(0, visibleHistoryCount) : []
  readonly property var feedbackRequests: !root ? [] : root.selectedPlayerProfile && root.searchPlayerCardTab === "matches" ? [playerHistory] : root.profileNetworkRequests
  width: parent ? parent.width : 0
  spacing: Style.space(12)
  visible: !!(root && (root.selectedPlayerProfile !== null || root.selectedClubProfile !== null))

  FutPlayerHistory {
    id: playerHistory
    athleteId: root && root.selectedPlayerProfile ? String(root.statsPlayerKey || "") : ""
    active: !!root && root.opened && root.searchPlayerCardTab === "matches" && !!root.selectedPlayerProfile && !root.spoilersHidden
  }

  // Minimal Top Navigation: Back + Breadcrumb + Pin/Compare
  Item {
    width: parent.width
    implicitHeight: Math.max(profileBackButton.implicitHeight, profileComparisonActions.implicitHeight, Style.space(26))

    Row {
      id: leftNavRow
      anchors.left: parent.left
      anchors.right: profileComparisonActions.left
      anchors.rightMargin: Style.space(8)
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(6)
      clip: true

      Button {
        id: profileBackButton
        focusable: true
        Accessible.role: Accessible.Button
        Accessible.name: tooltipText || text || "Back"
        anchors.verticalCenter: parent.verticalCenter
        height: Style.space(24)
        iconText: ""
        text: "Back"
        tooltipText: root ? root.profileNavBackLabel : "Back"
        fontFamily: root ? root.contentFontFamily : Style.font.family
        foreground: root ? root.contentForeground : Commons.Color.foreground
        accent: root ? root.favoriteTeamAccent : Commons.Color.accent
        fontSize: Style.font.caption
        iconSize: Style.space(10)
        horizontalPadding: Style.space(8)
        verticalPadding: Style.space(2)
        onClicked: if (root) root.navigateBackFromProfile()
      }

      FutActionArea {
        id: bClubHistArea
        actionLabel: "Return to club"
        visible: !!(root && root.clubProfileHistory !== null)
        width: visible ? bClubHistText.implicitWidth : 0
        height: bClubHistText.implicitHeight
        anchors.verticalCenter: parent.verticalCenter
        cursorShape: Qt.PointingHandCursor
        hoverEnabled: true
        onActivated: {
          if (!root) return
          root.selectedClubProfile = root.clubProfileHistory
          root.clubProfileHistory = null
          root.selectedPlayerProfile = null
          root.searchClubCardTab = "overview"
          root.resetPanelScroll()
        }
        Text {
          id: bClubHistText
          textFormat: Text.PlainText
          text: (root && root.clubProfileHistory) ? ("‹ " + (root.clubProfileHistory.shortDisplayName || root.clubProfileHistory.displayName || "Club")) : ""
          font.family: root ? root.contentFontFamily : Style.font.family
          font.pixelSize: Style.font.caption - 1
          color: bClubHistArea.containsMouse ? (root ? root.favoriteTeamAccent : Commons.Color.accent) : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
          font.bold: true
          elide: Text.ElideRight
          width: Math.min(implicitWidth, Math.max(Style.space(40), leftNavRow.width - profileBackButton.width - Style.space(10)))
        }
      }
    }

    Row {
      id: profileComparisonActions
      readonly property real buttonWidth: Math.max(profilePinButton.implicitWidth, profileCompareButton.visible ? profileCompareButton.implicitWidth : 0)
      readonly property real buttonHeight: Math.max(profilePinButton.implicitHeight, profileCompareButton.implicitHeight)
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      spacing: Style.space(4)

      Button {
        id: profilePinButton
        objectName: "profilePinButton"
        width: profileComparisonActions.buttonWidth
        height: profileComparisonActions.buttonHeight
        iconSize: fontSize
        text: (root && root.comparisonIndexOf(root.comparisonProfiles, root.comparisonKind, root.comparisonProfileId) >= 0) ? (root.comparisonProfiles.length >= 2 ? "Update" : "Update pin") : (root && root.comparisonProfiles.length >= 2 ? "Pin" : "Pin for comparison")
        iconText: ""
        focusable: true
        tooltipText: "Pin this profile for comparison (up to 4)"
        Accessible.name: tooltipText
        foreground: root ? root.contentForeground : Commons.Color.foreground
        accent: root ? root.favoriteTeamAccent : Commons.Color.accent
        fontFamily: root ? root.contentFontFamily : Style.font.family
        fontSize: Style.font.caption - 1
        enabled: !!(root && !root.searchPlayerLoading && !root.searchClubLoading && !root.playerStatsLoading)
        onClicked: {
          if (!root) return
          if (root.selectedPlayerProfile && !root.comparisonContext) {
            root.searchPlayerCardTab = "stats"
            root.ensurePlayerStats()
            root.setPlayerStatsTab("tournament")
            pinFeedback.text = "Choose a season and competition first."
          } else {
            pinFeedback.text = root.pinComparison()
          }
        }
      }

      Button {
        id: profileCompareButton
        objectName: "profileCompareButton"
        width: profileComparisonActions.buttonWidth
        height: profileComparisonActions.buttonHeight
        iconSize: fontSize
        visible: !!(root && root.comparisonProfiles.length >= 2)
        text: root ? ("Compare (" + root.comparisonProfiles.length + ")") : "Compare"
        tooltipText: "Compare pinned profiles"
        focusable: true
        Accessible.name: tooltipText
        foreground: root ? root.contentForeground : Commons.Color.foreground
        accent: root ? root.favoriteTeamAccent : Commons.Color.accent
        fontFamily: root ? root.contentFontFamily : Style.font.family
        fontSize: Style.font.caption - 1
        onClicked: if (root) root.openComparison()
      }
    }
  }

  Connections {
    target: root
    function onComparisonProfileIdChanged() { pinFeedback.text = "" }
  }

  Text {
    id: pinFeedback
    width: parent.width
    visible: text !== ""
    textFormat: Text.PlainText
    wrapMode: Text.WordWrap
    color: root ? root.contentForeground : Commons.Color.foreground
    opacity: 0.65
    font.family: root ? root.contentFontFamily : Style.font.family
    font.pixelSize: Style.font.caption - 1
  }

  // ==================== PLAYER PROFILE ====================
  Column {
    width: parent.width
    spacing: Style.space(12)
    visible: !!(root && root.selectedPlayerProfile !== null)

    ProfileViews.FutPlayerHero {
      root: profileDedicatedView.root
    }

    ProfileViews.FutPlayerInfoTab {
      root: profileDedicatedView.root
      visible: !!(root && root.searchPlayerCardTab === "info")
    }

    ProfileViews.FutPlayerStatsTab {
      root: profileDedicatedView.root
      visible: !!(root && root.searchPlayerCardTab === "stats")
    }

    // Minimal Matches Tab (open canvas, NO bar chart, crisp outcome accent + clean summary)
    Column {
      id: playerMatchesCol
      width: parent.width
      spacing: Style.space(10)
      visible: !!(root && root.searchPlayerCardTab === "matches")
      onVisibleChanged: if (visible) profileDedicatedView.visibleHistoryCount = profileDedicatedView.historyPageSize

      Item {
        width: parent.width
        height: Style.space(22)

        Row {
          anchors.left: parent.left
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(6)

          Button {
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"
            text: "‹"
            tooltipText: "Previous season"
            focusable: true
            height: Style.space(22)
            enabled: playerHistory.season > 1980 && !playerHistory.loading
            opacity: enabled ? 1.0 : 0.4
            onClicked: playerHistory.season--
          }

          Text {
            textFormat: Text.PlainText
            text: playerHistory.seasonLabel
            anchors.verticalCenter: parent.verticalCenter
            color: root ? root.contentForeground : Commons.Color.foreground
            font.family: root ? root.contentFontFamily : Style.font.family
            font.pixelSize: Style.font.caption
            font.bold: true
            Accessible.name: "Season " + text
          }

          Button {
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"
            text: "›"
            tooltipText: "Next season"
            focusable: true
            height: Style.space(22)
            enabled: playerHistory.season < new Date().getFullYear() + 1 && !playerHistory.loading
            opacity: enabled ? 1.0 : 0.4
            onClicked: playerHistory.season++
          }

          Button {
            Accessible.role: Accessible.Button
            Accessible.name: tooltipText || text || "Action"
            text: playerHistory.error ? "Retry" : "Refresh"
            focusable: true
            height: Style.space(22)
            enabled: !playerHistory.loading && playerHistory.retryInSeconds === 0
            opacity: enabled ? 1.0 : 0.4
            onClicked: playerHistory.refresh()
          }
        }

        Text {
          textFormat: Text.PlainText
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          visible: playerHistory.matches.length > 0
          text: playerHistory.matches.length + " matches"
          font.family: root ? root.contentFontFamily : Style.font.family
          font.pixelSize: Style.font.caption - 1
          color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
        }
      }

      FutSearchableDropdown {
        width: parent.width
        label: "Competition"
        value: playerHistory.competition
        options: [{ value: "", label: "Default competition" }].concat(playerHistory.competitions)
        foreground: root ? root.contentForeground : Commons.Color.foreground
        fontFamily: root ? root.contentFontFamily : Style.font.family
        accent: root ? root.favoriteTeamAccent : Commons.Color.accent
        onChanged: function(value) { playerHistory.competition = value }
      }

      Text {
        width: parent.width
        wrapMode: Text.WordWrap
        textFormat: Text.PlainText
        visible: playerHistory.loading || playerHistory.error !== "" || playerHistory.matches.length === 0
        text: playerHistory.loading ? "Loading match history…" : (playerHistory.error ? playerHistory.error : "No matches available for this season.")
        font.family: root ? root.contentFontFamily : Style.font.family
        font.pixelSize: Style.font.caption - 1
        color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
      }

      Column {
        width: parent.width
        spacing: Style.space(2)

        Repeater {
          objectName: "playerHistoryRows"
          model: playerMatchesCol.visible ? profileDedicatedView.displayedHistoryMatches : []
          delegate: Rectangle {
            required property var modelData
            required property int index
            readonly property string matchRes: String(modelData.result || "").toUpperCase()
            width: parent.width
            height: (modelData.leagueName && modelData.leagueName !== "") ? Style.space(52) : Style.space(42)
            radius: Style.space(5)
            color: Util.alpha(root ? root.contentForeground : Commons.Color.foreground, index % 2 === 0 ? 0.025 : 0.0)

            Rectangle {
              visible: parent.matchRes === "W" || parent.matchRes === "L" || parent.matchRes === "D"
              anchors.left: parent.left
              anchors.top: parent.top
              anchors.bottom: parent.bottom
              anchors.topMargin: Style.space(7)
              anchors.bottomMargin: Style.space(7)
              width: 2
              radius: 1
              color: parent.matchRes === "W" ? "#22c55e" : (parent.matchRes === "L" ? "#ef4444" : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.6))
            }

            Column {
              anchors.fill: parent
              anchors.margins: Style.space(7)
              anchors.leftMargin: Style.space(10)
              spacing: Style.space(2)

              Item {
                width: parent.width
                height: Style.space(12)
                visible: !!(modelData.leagueName && modelData.leagueName !== "")

                Text {
                  textFormat: Text.PlainText
                  anchors.left: parent.left
                  anchors.right: mDateTxt.left
                  anchors.rightMargin: Style.space(6)
                  anchors.verticalCenter: parent.verticalCenter
                  text: modelData.leagueName || ""
                  color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.5)
                  font.family: root ? root.contentFontFamily : Style.font.family
                  font.pixelSize: Style.font.caption - 2
                  elide: Text.ElideRight
                }

                Text {
                  id: mDateTxt
                  textFormat: Text.PlainText
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  text: modelData.date || ""
                  color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.55)
                  font.family: root ? root.contentFontFamily : Style.font.family
                  font.pixelSize: Style.font.caption - 2
                  visible: text !== ""
                }
              }

              Item {
                width: parent.width
                height: Style.space(15)

                Text {
                  id: mScoreTxt
                  textFormat: Text.PlainText
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  text: modelData.score || "—"
                  color: root ? root.contentForeground : Commons.Color.foreground
                  font.family: root ? root.contentFontFamily : Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: true
                }

                Text {
                  textFormat: Text.PlainText
                  anchors.left: parent.left
                  anchors.right: mScoreTxt.left
                  anchors.rightMargin: Style.space(8)
                  anchors.verticalCenter: parent.verticalCenter
                  text: modelData.matchTitle || (modelData.opponentName ? ("vs " + modelData.opponentName) : "Match")
                  color: root ? root.contentForeground : Commons.Color.foreground
                  font.family: root ? root.contentFontFamily : Style.font.family
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  elide: Text.ElideRight
                }
              }

              Item {
                width: parent.width
                height: Style.space(14)

                Row {
                  anchors.left: parent.left
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(8)

                  Text {
                    textFormat: Text.PlainText
                    text: "G: " + (modelData.goals !== undefined ? modelData.goals : "0")
                    color: parseInt(modelData.goals) > 0 ? (root ? root.favoriteTeamAccent : Commons.Color.accent) : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption - 1
                    font.bold: parseInt(modelData.goals) > 0
                  }

                  Text {
                    textFormat: Text.PlainText
                    text: "A: " + (modelData.assists !== undefined ? modelData.assists : "0")
                    color: parseInt(modelData.assists) > 0 ? (root ? root.favoriteTeamAccent : Commons.Color.accent) : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
                    font.family: root ? root.contentFontFamily : Style.font.family
                    font.pixelSize: Style.font.caption - 1
                    font.bold: parseInt(modelData.assists) > 0
                  }
                }

                Text {
                  textFormat: Text.PlainText
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  visible: !!(modelData.rating && modelData.rating !== "" && modelData.rating !== "—")
                  text: (modelData.rating && modelData.rating !== "—") ? ("Est. " + modelData.rating) : ""
                  color: (root && modelData.rating && modelData.rating !== "" && modelData.rating !== "—") ? root.ratingColor(modelData.rating) : Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
                  font.family: root ? root.contentFontFamily : Style.font.family
                  font.pixelSize: Style.font.caption - 1
                  font.bold: true
                }
              }
            }
          }
        }

        Button {
          objectName: "showMoreHistoryMatches"
          focusable: true
          visible: playerMatchesCol.visible && profileDedicatedView.displayedHistoryMatches.length < playerHistory.matches.length
          text: "Show " + Math.min(profileDedicatedView.historyPageSize, playerHistory.matches.length - profileDedicatedView.displayedHistoryMatches.length) + " more matches"
          Accessible.name: text
          onClicked: profileDedicatedView.visibleHistoryCount = Math.min(playerHistory.matches.length, profileDedicatedView.visibleHistoryCount + profileDedicatedView.historyPageSize)
        }
      }
    }
  }

  // ==================== CLUB PROFILE ====================
  Column {
    width: parent.width
    spacing: Style.space(12)
    visible: !!(root && root.selectedClubProfile !== null)

    ProfileViews.FutClubHero {
      root: profileDedicatedView.root
    }

    Item {
      width: parent.width
      height: Style.space(16)
      visible: !!(root && root.searchClubLoading)
      Text {
        anchors.centerIn: parent
        textFormat: Text.PlainText
        text: "Updating club stats & fixtures…"
        font.family: root ? root.contentFontFamily : Style.font.family
        font.pixelSize: Style.font.caption - 1
        color: Qt.darker(root ? root.contentForeground : Commons.Color.foreground, 1.45)
      }
    }

    ProfileViews.FutClubOverviewTab {
      root: profileDedicatedView.root
      visible: !!(root && root.searchClubCardTab === "overview")
    }

    ProfileViews.FutClubSquadTab {
      root: profileDedicatedView.root
      visible: !!(root && root.searchClubCardTab === "squad")
    }

    ProfileViews.FutClubFixturesTab {
      root: profileDedicatedView.root
      visible: !!(root && root.searchClubCardTab === "fixtures")
    }
  }
}
