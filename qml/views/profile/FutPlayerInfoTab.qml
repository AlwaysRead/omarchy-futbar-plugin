import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "../../components"
import "../../services/FutNetwork.js" as FutNetwork

// Clean open-canvas Player Info view with balanced grids and right-aligned fees.
Column {
  id: infoTab
  property var root: null
  readonly property var profile: root ? root.selectedPlayerProfile : null
  readonly property color fg: root ? root.contentForeground : Commons.Color.foreground
  readonly property color accentColor: root ? root.favoriteTeamAccent : Commons.Color.accent
  readonly property string fontFam: root ? root.contentFontFamily : Style.font.family
  readonly property int maxVisibleTransfers: 20
  readonly property int maxTransferRows: 40
  property int visibleTransferCount: maxVisibleTransfers
  readonly property var displayedTransferHistory: profile && Array.isArray(profile.transferHistory)
    ? profile.transferHistory.slice(0, Math.min(visibleTransferCount, maxTransferRows)) : []

  onProfileChanged: visibleTransferCount = maxVisibleTransfers

  width: parent ? parent.width : 0
  spacing: Style.space(12)

  // Bio Specs
  Row {
    width: parent.width
    spacing: Style.space(8)

    FutMetricCell {
      width: (parent.width - Style.space(16)) / 3
      label: "AGE"
      value: (infoTab.profile && infoTab.profile.age) ? String(infoTab.profile.age) : "—"
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }
    FutMetricCell {
      width: (parent.width - Style.space(16)) / 3
      label: "HEIGHT"
      value: (infoTab.profile && infoTab.profile.displayHeight) ? String(infoTab.profile.displayHeight) : "—"
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }
    FutMetricCell {
      width: (parent.width - Style.space(16)) / 3
      label: "WEIGHT"
      value: (infoTab.profile && infoTab.profile.displayWeight) ? String(infoTab.profile.displayWeight) : "—"
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }
  }

  Row {
    width: parent.width
    spacing: Style.space(8)
    visible: !!(infoTab.profile && (infoTab.profile.dateOfBirth !== "" || infoTab.profile.birthplace !== ""))

    FutMetricCell {
      width: (parent.width - Style.space(8)) / 2
      visible: !!(infoTab.profile && infoTab.profile.dateOfBirth !== "")
      label: "BORN"
      value: (infoTab.profile && infoTab.profile.dateOfBirth) ? String(infoTab.profile.dateOfBirth) : ""
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }
    FutMetricCell {
      width: (parent.width - Style.space(8)) / 2
      visible: !!(infoTab.profile && infoTab.profile.birthplace !== "")
      label: "BIRTHPLACE"
      value: (infoTab.profile && infoTab.profile.birthplace) ? String(infoTab.profile.birthplace) : ""
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }
  }

  // National Team
  Column {
    width: parent.width
    spacing: Style.space(6)
    visible: !!(infoTab.profile && ((infoTab.profile.nationalTeams && infoTab.profile.nationalTeams.length > 0) || (infoTab.profile.flag && infoTab.profile.flag !== "") || (infoTab.profile.citizenship && infoTab.profile.citizenship !== "")))

    Rectangle { width: parent.width; height: 1; color: Util.alpha(infoTab.fg, 0.08) }
    FutSectionHeader { title: "NATIONAL TEAM"; foreground: infoTab.fg; fontFamily: infoTab.fontFam }

    Repeater {
      objectName: "playerNationalTeamsRows"
      model: !infoTab.visible ? [] : (infoTab.profile && infoTab.profile.nationalTeams && infoTab.profile.nationalTeams.length > 0)
        ? infoTab.profile.nationalTeams.slice(0, 12)
        : (infoTab.profile && infoTab.profile.citizenship !== "" ? [{
            name: infoTab.profile.citizenship,
            type: "Senior National Team",
            isYouth: false,
            seasons: "",
            seasonCount: "",
            logo: infoTab.profile.flag
          }] : [])
      delegate: Item {
        required property var modelData
        width: parent.width
        height: Style.space(24)

        Row {
          anchors.left: parent.left
          anchors.right: natMetaRow.left
          anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(8)

          FutRemoteImage {
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(22)
            height: Style.space(14)
            remoteSource: modelData.logo || ""
            fillMode: Image.PreserveAspectFit
            sourceSize: Qt.size(120, 80)
            mipmap: true
            smooth: true
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.name || "National Team"
            color: infoTab.fg
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption
            font.bold: true
            elide: Text.ElideRight
            width: Math.max(0, parent.width - Style.space(30))
          }
        }

        Row {
          id: natMetaRow
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(8)

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.isYouth ? "Youth" : "Senior"
            font.pixelSize: Style.font.caption - 1
            color: modelData.isYouth ? Qt.darker(infoTab.fg, 1.5) : infoTab.accentColor
            font.family: infoTab.fontFam
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.seasons || (modelData.seasonCount ? (modelData.seasonCount + " yrs") : "")
            color: Qt.darker(infoTab.fg, 1.5)
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption - 1
            visible: text !== ""
          }
        }
      }
    }
  }

  // Career Clubs
  Column {
    width: parent.width
    spacing: Style.space(2)
    visible: !!(infoTab.profile && infoTab.profile.careerHistory && infoTab.profile.careerHistory.length > 0)

    Rectangle { width: parent.width; height: 1; color: Util.alpha(infoTab.fg, 0.08) }
    FutSectionHeader {
      title: "CAREER CLUBS"
      trailing: infoTab.profile && infoTab.profile.careerHistory ? String(infoTab.profile.careerHistory.length) : ""
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }

    Repeater {
      objectName: "playerCareerRows"
      model: infoTab.visible && infoTab.profile && Array.isArray(infoTab.profile.careerHistory) ? infoTab.profile.careerHistory.slice(0, 10) : []
      delegate: Item {
        required property var modelData
        width: parent.width
        height: Style.space(28)

        Rectangle {
          anchors.fill: parent
          radius: Style.space(4)
          color: careerClubArea.containsMouse ? Util.alpha(infoTab.accentColor, 0.1) : "transparent"
          Behavior on color { ColorAnimation { duration: root && root.reducedMotion ? 0 : 120 } }
        }

        Row {
          anchors.left: parent.left
          anchors.leftMargin: Style.space(4)
          anchors.right: careerYearsRow.left
          anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(8)

          FutRemoteImage {
            width: Style.space(18)
            height: width
            anchors.verticalCenter: parent.verticalCenter
            remoteSource: modelData.teamLogo || ""
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            width: Math.max(0, parent.width - (String(modelData.teamLogo || "") !== "" ? Style.space(26) : 0))
            text: (modelData.name && modelData.name !== "") ? modelData.name : ((root && root.teamNameCache && root.teamNameCache[modelData.teamId]) ? root.teamNameCache[modelData.teamId] : "Club")
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption
            font.bold: true
            color: careerClubArea.containsMouse ? infoTab.accentColor : infoTab.fg
            elide: Text.ElideRight
          }
        }

        Row {
          id: careerYearsRow
          anchors.right: parent.right
          anchors.rightMargin: Style.space(4)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(4)

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.years || ""
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption - 1
            color: Qt.darker(infoTab.fg, 1.5)
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: "›"
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption
            color: careerClubArea.containsMouse ? infoTab.accentColor : Qt.darker(infoTab.fg, 1.8)
          }
        }

        FutActionArea {
          id: careerClubArea
          anchors.fill: parent
          hoverEnabled: true
          cursorShape: Qt.PointingHandCursor
          actionLabel: "Filter stats for club"
          onActivated: {
            if (!root) return
            root.searchPlayerCardTab = "stats"
            root.setPlayerStatsTab("club")
            root.selectClubFilter(modelData.teamId)
          }
        }
      }
    }
  }

  // Transfer History (clubs left-aligned, fee crisp right-aligned)
  Column {
    width: parent.width
    spacing: Style.space(2)
    visible: !!(infoTab.profile && infoTab.profile.transferHistory && infoTab.profile.transferHistory.length > 0)

    Rectangle { width: parent.width; height: 1; color: Util.alpha(infoTab.fg, 0.08) }
    FutSectionHeader {
      title: "TRANSFERS"
      trailing: {
        var total = infoTab.profile ? Number(infoTab.profile.transferHistoryTotal) || (infoTab.profile.transferHistory ? infoTab.profile.transferHistory.length : 0) : 0
        return total > infoTab.displayedTransferHistory.length
          ? infoTab.displayedTransferHistory.length + " of " + total
          : String(total || "")
      }
      foreground: infoTab.fg
      fontFamily: infoTab.fontFam
    }

    Repeater {
      objectName: "playerTransferRows"
      model: infoTab.visible ? infoTab.displayedTransferHistory : []
      delegate: Item {
        required property var modelData
        width: parent.width
        height: Style.space(26)

        Rectangle {
          anchors.fill: parent
          radius: Style.space(4)
          color: transferMouseArea.containsMouse ? Util.alpha(infoTab.fg, 0.05) : "transparent"
          Behavior on color { ColorAnimation { duration: 120 } }
        }

        MouseArea { id: transferMouseArea; anchors.fill: parent; hoverEnabled: true }

        ToolTip {
          visible: transferMouseArea.containsMouse
          delay: 300
          timeout: 4000
          text: (modelData.fromName || "Unknown") + " → " + (modelData.toName || "Unknown") + " : " + (modelData.fee || "") + (modelData.date ? (" (" + modelData.date + ")") : "")
          contentItem: Text {
            textFormat: Text.PlainText
            text: (modelData.fromName || "Unknown") + " → " + (modelData.toName || "Unknown") + " : " + (modelData.fee || "") + (modelData.date ? (" (" + modelData.date + ")") : "")
            color: infoTab.fg
            font.family: infoTab.fontFam
            font.pixelSize: Style.font.caption - 1
          }
        }

        Row {
          anchors.left: parent.left
          anchors.leftMargin: Style.space(4)
          anchors.right: feeTxt.left
          anchors.rightMargin: Style.space(8)
          anchors.verticalCenter: parent.verticalCenter
          spacing: Style.space(5)

          Text {
            id: transferDateTxt
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: modelData.year || modelData.date || "—"
            font.pixelSize: Style.font.caption - 1
            font.bold: true
            color: infoTab.accentColor
            font.family: infoTab.fontFam
            width: Style.space(32)
          }

          FutRemoteImage {
            objectName: "playerTransferFromLogo"
            anchors.verticalCenter: parent.verticalCenter
            width: (source && String(source) !== "") ? Style.space(14) : 0
            height: width
            remoteSource: modelData.fromLogo || ""
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: (modelData.fromShort && modelData.fromShort !== "" && modelData.fromShort !== "Unknown")
              ? modelData.fromShort
              : ((modelData.fromAbbr && modelData.fromAbbr !== "")
                ? modelData.fromAbbr
                : (root ? root.teamTabLabel(modelData.fromName, "", "short", modelData.fromId) : (modelData.fromName || "Unknown")))
            font.pixelSize: Style.font.caption
            color: infoTab.fg
            font.family: infoTab.fontFam
            elide: Text.ElideRight
            maximumLineCount: 1
            width: Math.min(implicitWidth, Math.max(Style.space(30), (parent.width - transferDateTxt.width - Style.space(54)) / 2))
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: "→"
            font.pixelSize: Style.font.caption - 1
            color: infoTab.accentColor
            font.family: infoTab.fontFam
          }

          FutRemoteImage {
            objectName: "playerTransferToLogo"
            anchors.verticalCenter: parent.verticalCenter
            width: (source && String(source) !== "") ? Style.space(14) : 0
            height: width
            remoteSource: modelData.toLogo || ""
            fillMode: Image.PreserveAspectFit
            mipmap: true
            smooth: true
          }

          Text {
            textFormat: Text.PlainText
            anchors.verticalCenter: parent.verticalCenter
            text: (modelData.toShort && modelData.toShort !== "" && modelData.toShort !== "Unknown")
              ? modelData.toShort
              : ((modelData.toAbbr && modelData.toAbbr !== "")
                ? modelData.toAbbr
                : (root ? root.teamTabLabel(modelData.toName, "", "short", modelData.toId) : (modelData.toName || "Unknown")))
            font.pixelSize: Style.font.caption
            color: infoTab.fg
            font.family: infoTab.fontFam
            elide: Text.ElideRight
            maximumLineCount: 1
            width: Math.min(implicitWidth, Math.max(Style.space(30), (parent.width - transferDateTxt.width - Style.space(54)) / 2))
          }
        }

        Text {
          id: feeTxt
          textFormat: Text.PlainText
          anchors.right: parent.right
          anchors.rightMargin: Style.space(4)
          anchors.verticalCenter: parent.verticalCenter
          text: modelData.fee || "—"
          font.pixelSize: Style.font.caption - 1
          font.bold: true
          color: (modelData.type === "Fee" || (modelData.rawAmount > 0)) ? infoTab.accentColor : Qt.darker(infoTab.fg, 1.45)
          font.family: infoTab.fontFam
        }
      }
    }

    Button {
      objectName: "showMoreTransfers"
      focusable: true
      visible: infoTab.visible && infoTab.displayedTransferHistory.length < Math.min(infoTab.maxTransferRows, infoTab.profile && infoTab.profile.transferHistory ? infoTab.profile.transferHistory.length : 0)
      text: "Show more transfers"
      Accessible.name: text
      onClicked: infoTab.visibleTransferCount = Math.min(infoTab.maxTransferRows, infoTab.visibleTransferCount + infoTab.maxVisibleTransfers)
    }
  }

  Button {
    focusable: true
    Accessible.role: Accessible.Button
    Accessible.name: tooltipText || text || "View Career Profile on ESPN"
    width: parent.width
    iconText: "󰖟"
    text: "View Career Profile on ESPN"
    fontFamily: infoTab.fontFam
    foreground: infoTab.fg
    accent: infoTab.fg
    fontSize: Style.font.caption
    iconSize: Style.font.caption
    horizontalPadding: Style.space(8)
    verticalPadding: Style.space(4)
    visible: !!(infoTab.profile && infoTab.profile.webUrl && infoTab.profile.webUrl !== "")
    onClicked: {
      if (infoTab.profile && infoTab.profile.webUrl !== "") {
        var url = FutNetwork.safeProfileUrl(infoTab.profile.webUrl)
        if (url !== "") Qt.openUrlExternally(url)
      }
    }
  }
}
