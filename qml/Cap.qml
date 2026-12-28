// Nemoview - one key of the keyboard.
import QtQuick 2.0
import "Theme.js" as T

Rectangle {
    id: cap
    property string label: ""
    property bool strong: false
    property bool lit: false
    property bool repeats: false                  // as long as it is held
    signal tapped()
    height: 62; radius: 12
    color: strong ? (press.pressed ? T.primaryDown : T.primary) : press.pressed || lit ? T.line : T.card
    Text { anchors.centerIn: parent; text: cap.label; color: T.text; font.pixelSize: cap.label.length > 1 ? 24 : 30 }
    MouseArea { id: press; anchors.fill: parent; onPressed: cap.tapped() }
    Timer { interval: 150; repeat: true; running: cap.repeats && press.pressed && wait.done; onTriggered: cap.tapped() }
    Timer { id: wait; property bool done: false; interval: 500; running: cap.repeats && press.pressed; onRunningChanged: if (running) done = false; onTriggered: done = true }
}
