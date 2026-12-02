import QtQuick
import qs.Commons
import qs.Ui

Item {
  id: player
  required property var playerData
  property color teamColor: "#b91c1c"
  property string fontFamily: "sans-serif"
  readonly property real jerseyCenterY: portrait.y + portrait.height / 2
  readonly property var events: playerData.pitchEvents || []
  readonly property var contributions: events.filter(function(e) { return e.kind === "goal" || e.kind === "assist" })
  readonly property var cards: events.filter(function(e) { return e.kind === "yellow" || e.kind === "red" })
  readonly property var substitution: events.filter(function(e) { return e.kind === "subIn" || e.kind === "subOut" })[0] || null
  readonly property bool hasRating: !playerData.ratingEstimated && Number(playerData.rating) > 0
  readonly property color ratingTint: Number(playerData.rating) >= 7 ? "#35c77b" : Number(playerData.rating) >= 5 ? "#f59b45" : "#ef6464"
  readonly property string eventDescription: events.map(function(event) { return event.description }).join("\n")
  width: Style.space(84)
  height: name.y + name.height + Style.space(2)
  Accessible.role: Accessible.StaticText
  Accessible.name: playerData.name + (eventDescription ? "\n" + eventDescription : "")

  Item {
    id: portrait
    y: Style.space(16)
    anchors.horizontalCenter: parent.horizontalCenter
    width: Style.space(38); height: width
    FutRemoteImage {
      id: kitImage
      anchors.fill: parent
      remoteSource: player.playerData.jerseyImage || ""
      sourceSize.width: Style.space(80); sourceSize.height: Style.space(80)
      fillMode: Image.PreserveAspectFit
      asynchronous: true; cache: true; mipmap: true
      showFallback: false
      visible: status === Image.Ready
    }
    Canvas {
      anchors.fill: parent
      visible: kitImage.status !== Image.Ready
      property color kitColor: player.teamColor
      onKitColorChanged: requestPaint()
      onPaint: {
        var c = getContext("2d"); c.reset()
        c.fillStyle = kitColor; c.strokeStyle = Qt.lighter(kitColor, 1.6); c.lineWidth = 1
        c.beginPath(); c.moveTo(width*.32, height*.1); c.lineTo(width*.14, height*.2)
        c.lineTo(width*.04, height*.43); c.lineTo(width*.22, height*.5)
        c.lineTo(width*.25, height*.37); c.lineTo(width*.25, height*.9)
        c.lineTo(width*.75, height*.9); c.lineTo(width*.75, height*.37)
        c.lineTo(width*.78, height*.5); c.lineTo(width*.96, height*.43)
        c.lineTo(width*.86, height*.2); c.lineTo(width*.68, height*.1)
        c.quadraticCurveTo(width*.5,height*.26,width*.32,height*.1)
        c.closePath(); c.fill(); c.stroke()
      }
    }
    Text {
      anchors.centerIn: parent
      anchors.verticalCenterOffset: Style.space(2)
      visible: kitImage.status !== Image.Ready
      textFormat: Text.PlainText
      text: player.playerData.jersey || "–"
      color: "white"
      font.family: player.fontFamily
      font.pixelSize: Style.space(14)
      font.weight: Font.DemiBold
    }
  }

  // Minutes sit above the outgoing/incoming arrow, clear of the name.
  Column {
    visible: player.substitution !== null
    x: portrait.x - Style.space(9)
    y: Style.space(1)
    spacing: Style.space(2)
    Text {
      textFormat: Text.PlainText
      text: player.substitution ? player.substitution.label : ""
      color: "#f3fff7"
      font.family: player.fontFamily
      font.pixelSize: Style.space(10)
      font.weight: Font.Medium
    }
    FutPitchEvent {
      event: player.substitution || ({kind: "subOut"})
      fontFamily: player.fontFamily
    }
  }
  Rectangle {
    visible: player.hasRating
    x: Math.min(portrait.x + portrait.width - Style.space(8), player.width - width)
    y: portrait.y - Style.space(3)
    width: Style.space(29); height: Style.space(16)
    radius: height / 2
    color: player.ratingTint
    Text {
      anchors.centerIn: parent
      textFormat: Text.PlainText
      text: player.hasRating ? Number(player.playerData.rating).toFixed(1) : ""
      color: "#ffffff"
      font.family: player.fontFamily
      font.pixelSize: Style.space(10)
      font.weight: Font.DemiBold
    }
  }
  Item {
    x: portrait.x - Style.space(8)
    y: portrait.y + portrait.height - Style.space(10)
    width: Style.space(15); height: Style.space(12)
    Repeater {
      model: player.cards
      FutPitchIcon {
        required property var modelData
        required property int index
        kind: modelData.kind
        width: Style.space(10); height: Style.space(13)
        x: index * Style.space(4)
        y: -index * Style.space(3)
      }
    }
  }

  Row {
    x: Math.min(portrait.x + portrait.width - Style.space(9), player.width - implicitWidth)
    y: portrait.y + portrait.height - Style.space(12)
    spacing: Style.space(1)
    Repeater {
      model: player.contributions
      FutPitchEvent { required property var modelData; event: modelData; fontFamily: player.fontFamily }
    }
  }
  Text {
    id: name
    y: portrait.y + portrait.height + Style.space(7)
    width: parent.width
    height: Style.space(16)
    textFormat: Text.PlainText
    text: (player.playerData.jersey ? player.playerData.jersey + " " : "")
      + (player.playerData.pitchName || player.playerData.shortName || player.playerData.name)
    color: "#f4fff8"
    font.family: player.fontFamily
    font.pixelSize: Style.space(11)
    font.weight: Font.Medium
    horizontalAlignment: Text.AlignHCenter
    elide: Text.ElideRight
  }
  MouseArea { id: hover; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.NoButton }
  PanelToolTip {
    visible: hover.containsMouse
    text: player.playerData.name + (player.hasRating ? " · " + Number(player.playerData.rating).toFixed(1) : "")
      + (player.eventDescription ? "\n" + player.eventDescription : "")
  }
}
