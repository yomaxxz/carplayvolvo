// Nemoview - a round button with a picture and no words; `name` says what it does.
import QtQuick 2.0
import "Theme.js" as T

Rectangle {
    id: key
    property string name: ""
    property string picture: ""
    signal tapped()
    width: 72; height: 72; radius: 36
    opacity: enabled ? 1 : 0.35
    color: press.pressed ? T.line : T.card
    Image { anchors.centerIn: parent; width: 44; height: 44; source: key.picture }
    MouseArea { id: press; anchors.fill: parent; onClicked: key.tapped() }
}
