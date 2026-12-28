// Nemoview - a button; strong: the one to press next.
import QtQuick 2.0
import "Theme.js" as T

Rectangle {
    id: key
    property string label: ""
    property bool strong: false
    signal tapped()
    height: 92; radius: 18
    opacity: enabled ? 1 : 0.4
    color: strong ? (press.pressed ? T.primaryDown : T.primary) : (press.pressed ? T.line : T.card)
    Text { anchors.centerIn: parent; text: key.label; color: key.strong ? T.onPrimary : T.text; font.pixelSize: 32 }
    MouseArea { id: press; anchors.fill: parent; onClicked: key.tapped() }
}
