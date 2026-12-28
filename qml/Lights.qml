// Nemoview - a game: turn all lights off. A tap turns a light and its neighbours over. Taps only, as the unit does not tell the page of every swipe.
import QtQuick 2.0
import "Theme.js" as T

Item {
    id: game
    property var lit: []                          // 25 times whether it is on, row by row
    property int moves: 0
    property bool won: lit.length === 25 && lit.indexOf(true) < 0

    function turned(from, i) {
        var to = from.slice(), x = i % 5
        to[i] = !to[i]
        if (x > 0) to[i - 1] = !to[i - 1]
        if (x < 4) to[i + 1] = !to[i + 1]
        if (i > 4) to[i - 5] = !to[i - 5]
        if (i < 20) to[i + 5] = !to[i + 5]
        return to
    }
    function begin() {                            // from all off by taps, so that there is always a way back
        var l = [], i
        do {
            for (i = 0; i < 25; i++) l[i] = false
            for (i = 0; i < 25; i++) if (Math.random() < 0.4) l = turned(l, i)
        } while (l.indexOf(true) < 0)
        lit = l; moves = 0
    }
    Component.onCompleted: begin()

    Grid {
        columns: 5; spacing: 12
        anchors.horizontalCenter: parent.horizontalCenter
        Repeater {
            model: 25
            Rectangle {
                objectName: "light" + index
                width: (game.height - 48) / 5; height: width; radius: 20
                color: game.lit[index] ? T.good : T.card
                MouseArea { anchors.fill: parent; enabled: !game.won; onPressed: { game.lit = game.turned(game.lit, index); game.moves++ } }
            }
        }
    }
}
