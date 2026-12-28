// Nemoview - a tile of the dashboard: a small one has its picture above its name and how it stands, a wide one beside them.
import QtQuick 2.0
import "Theme.js" as T

Rectangle {
    id: tile
    property string name: ""
    property string detail: ""
    property string picture: ""
    property string look: "card"                  // "card", "primary" or "light"
    property bool wide: width > 250
    property bool still: false                    // nothing to tap
    signal tapped()
    radius: 18
    opacity: enabled ? 1 : 0.4
    color: look === "primary" ? (press.pressed ? T.primaryDown : T.primary) : look === "light" ? (press.pressed ? T.lightDown : T.light) : press.pressed ? T.line : T.card
    Image {
        x: tile.wide ? 24 : (parent.width - width) / 2
        y: tile.wide ? (parent.height - height) / 2 : (parent.height - height - 34 - (tile.detail ? detail.height : 0)) / 2
        width: 64; height: 64; source: tile.picture
    }
    Text {
        id: title
        x: tile.wide ? 112 : 4; width: parent.width - x - (tile.wide ? 16 : 4)
        y: tile.wide ? (parent.height - height - (tile.detail ? detail.height + 2 : 0)) / 2 : (parent.height + 64 - 34 - (tile.detail ? detail.height : 0)) / 2 + 6
        horizontalAlignment: tile.wide ? Text.AlignLeft : Text.AlignHCenter
        text: tile.name; font.pixelSize: tile.wide ? 30 : 23; elide: Text.ElideRight
        color: tile.look === "light" ? T.onLight : tile.look === "primary" ? T.onPrimary : T.text
    }
    Text {
        id: detail
        x: title.x; y: title.y + title.height + 2; width: title.width; visible: text !== ""
        horizontalAlignment: title.horizontalAlignment
        text: tile.detail; font.pixelSize: tile.wide ? 22 : 20; wrapMode: Text.WordWrap
        color: tile.look === "light" ? T.onLight2 : tile.look === "primary" ? T.onPrimary2 : T.text2
    }
    MouseArea { id: press; anchors.fill: parent; enabled: !tile.still; onClicked: tile.tapped() }
}
