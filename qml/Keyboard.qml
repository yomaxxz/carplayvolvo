// Nemoview - the keyboard of the browser. A key tells its character; 8 is backspace, 13 the last key.
import QtQuick 2.0
import "Theme.js" as T

Item {
    id: board
    property bool shift: false
    property bool signs: false
    property string enter: "Go"
    signal key(int code)
    height: 376

    property var rows: signs ? ["1234567890", "@#%&*-+=()", "!\"':;?/\\_~", "$[]{}<>|"] : ["1234567890", "qwertyuiop", "asdfghjkl", "zxcvbnm"]
    property real unit: (width - 24 - 9 * 8) / 10

    Column {
        x: 12; y: 12; spacing: 8
        Repeater {
            model: 4
            Row {
                property int line: index
                spacing: 8
                anchors.horizontalCenter: parent.horizontalCenter
                Cap { visible: line === 3 && !board.signs; objectName: line === 3 ? "shift" : ""; width: board.unit * 1.4; label: "Aa"; lit: board.shift; onTapped: board.shift = !board.shift }
                Repeater {
                    model: board.rows[line].length
                    Cap {
                        objectName: "key" + board.rows[line].charAt(index)
                        width: board.unit
                        label: board.shift ? board.rows[line].charAt(index).toUpperCase() : board.rows[line].charAt(index)
                        onTapped: { board.key(label.charCodeAt(0)); board.shift = false }
                    }
                }
                Cap { visible: line === 3; objectName: line === 3 ? "backspace" : ""; width: board.unit * 1.4; label: "Del"; repeats: true; onTapped: board.key(8) }
            }
        }
        Row {
            spacing: 8
            anchors.horizontalCenter: parent.horizontalCenter
            Cap { objectName: "signs"; width: board.unit * 1.4; label: board.signs ? "abc" : "#+="; onTapped: board.signs = !board.signs }
            Cap { objectName: "slash"; width: board.unit; label: "/"; onTapped: board.key(47) }
            Cap { objectName: "space"; width: board.unit * 4; label: "Space"; onTapped: board.key(32) }
            Cap { objectName: "dot"; width: board.unit; label: "."; onTapped: board.key(46) }
            Cap { objectName: "enter"; width: board.unit * 2; label: board.enter; strong: true; onTapped: board.key(13) }
        }
    }
}
