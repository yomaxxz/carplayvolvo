// Nemoview - the dashboard with its tiles, a browser, a game, and the place for the iPhone's picture.
//
// The window covers all 768 x 1024 pixels, see-through; view/shell.cpp sets the properties below. 748 x 856 of it are the app's in
// full view. view/screen.c draws the iPhone's picture over this page.
import QtQuick 2.0
import "Theme.js" as T

Item {
    id: plane
    width: 768; height: 1024

    property int safeX: 0
    property int safeY: 0
    property int safeWidth: 0
    property int safeHeight: 0
    property int freeY: 0                         // on the home screen a banner of the unit covers what is above
    property int layoutState: 0                   // 3: a place on the home screen, 4: full view
    property int planeMode: 0                     // 1: DirectShow draws CarPlay on the unit's video plane
    property int car: 0                           // the car's CarPlay program. -2: another one than we know, -1: out of reach, 0: not found yet, 1: there, 2: with an iPhone
    property int size: 0                          // 0: the car's own, 1: full once the iPhone is unplugged, 2: full
    property int live: 0                          // 0: no, 1: the iPhone is asked, 2: its picture is there, 3: it connects once more for the full size, below 0: why it ended
    property int pictureHeight: 0                 // of the iPhone's picture while it is on the screen
    property int saving: 0                        // the unit's display code, see view/filters.c. 1: is being written down, 2: is there, 3: it did not work
    onSavingChanged: { savingSaid = false; if (saving > 1) savingDone.restart(); else savingDone.stop() }
    property bool savingSaid: false
    Timer { id: savingDone; objectName: "savingDone"; interval: 10000; onTriggered: plane.savingSaid = true }      // then the date and the iPhone are back in their place
    property string savingText: savingSaid ? "" : saving === 1 ? "The display code is being saved." : saving === 2 ? "The display code is saved with the logs." : saving === 3 ? "The display code could not be saved." : ""
    signal fullScreenAsked()
    property int hold: 0                          // why full view does not come by itself. 1: the camera or a call has the screen, 2: the last start ended badly
    signal command(int what, int value)           // 1: the full size, from the iPhone's next connection on; 2: show CarPlay, 1 for a tap, 2 without one, 0 ends it; 3: a finger comes down on it; 4: its last picture stays; 5: the unit's display code is written down; 10 to 18: the browser (view/web.h)
    property int webState: 0                      // the browser's, see Browser.qml
    property int webProgress: 0
    property int webTyping: 0
    property string webUrl: ""
    property string webTitle: ""
    property bool large: size === 1 || size === 2 // what is wanted
    property bool full: layoutState === 4
    property bool showing: full && live === 2
    property bool back: false                     // the picture was there and is asked for again, as after the reversing camera: the last one stays until then. If there is none, the screen is plain, and not the dashboard
    property bool still: back && !comingBack.late
    onStillChanged: command(4, still ? 1 : 0)
    property int liveBefore: 0
    onLiveChanged: { back = full && page === "home" && live === 1 && (back || liveBefore === 2); liveBefore = live; straight() }

    // The app has just been opened: once an iPhone is there, full view comes by itself. Only once: after the key for the home screen the app stays there.
    // Taken over from nis057489's CarPlay Full
    property bool fresh: true                     // it has not been in full view since it was opened
    property bool opening: false
    onLayoutStateChanged: {
        if (layoutState === 3) { if (fresh && !opening) { opening = true; patience.restart(); straight() }; return }
        opening = false
        if (layoutState === 2) fresh = true; else if (layoutState === 4) fresh = false
    }
    onHoldChanged: straight()
    function mayGo() { return opening && layoutState === 3 && (car === 2 || live === 3) && hold === 0 }      // live 3: the iPhone is connecting once more already
    function straight() { if (mayGo()) goFull.restart() }
    Timer { id: goFull; interval: 400; onTriggered: if (plane.mayGo()) { plane.opening = false; plane.fullScreenAsked() } }      // the unit is still moving the tile
    Timer { id: patience; objectName: "patience"; interval: 120000; onTriggered: plane.opening = false }      // an iPhone that comes much later does not take the screen

    property date now: new Date()
    Timer { interval: 2000; repeat: true; triggeredOnStart: true; running: true; onTriggered: plane.now = new Date() }

    property string page: "home"                  // what full view shows: "home" the dashboard, "game", "web"
    onPageChanged: {
        if (page !== "web") browser.close()
        if (!full) return
        if (page !== "home") command(2, 0)                          // CarPlay does not come up over the browser or the game
        else if (car === 1) command(2, 2)
    }
    onShowingChanged: if (showing) page = "home"
    function go(site) { page = "web"; browser.open(site) }
    onFullChanged: {
        if (full) { command(2, 2); return }                         // CarPlay opens by itself, now or when an iPhone is connected
        back = false; page = "home"; command(2, 0)
    }

    property string why: live === -1 ? "The car's CarPlay picture was not found." : live === -2 ? "The car's CarPlay program did not answer."
                       : live === -3 ? "The iPhone sent no picture." : live === -4 ? "The car has no second video decoder free." : ""
    property string carplay: {
        if (car === -3) return "Another CarPlay app is still open. Nemoplay starts when it has closed."
        if (car === -2) return "This car has another CarPlay program. Nothing was changed."
        if (car === -1) return "The car's CarPlay program is out of reach. Nothing was changed."
        if (live === 1) return "Asking the iPhone for its picture. Tap to stop."
        if (live === 3) return "The iPhone is connecting once more, for full view. This can take half a minute."
        if (live === -5) return "The iPhone sends no picture yet. Unplug it and connect it again. CarPlay then opens here by itself."
        if (live < 0) return why + " Tap to try once more."
        if (car === 0) return "Looking for the car's CarPlay program."
        if (car === 1) return "Connect the iPhone. CarPlay opens here by itself."
        return "The iPhone is connected. Tap to open."
    }
    onCarChanged: {
        if (car === 1 && full && page === "home") command(2, 2)      // the iPhone was unplugged: the next one opens by itself, too
        straight()
    }

    Rectangle {
        id: box
        objectName: "box"
        visible: plane.safeWidth > 0
        x: plane.safeX; y: plane.freeY
        width: plane.safeWidth; height: plane.safeY + plane.safeHeight - plane.freeY
        clip: true
        color: plane.showing && plane.planeMode ? "transparent" : T.surface

        Item {
            id: comingBack
            objectName: "comingBack"
            anchors.fill: parent
            visible: plane.back
            property bool late: false                   // then the last picture goes, and there is a way out while the camera or a call has the screen for long. Without them carplay.c gives up earlier, and the dashboard says why
            onVisibleChanged: late = false
            Timer { interval: 60000; running: comingBack.visible; onTriggered: comingBack.late = true }
            Key {
                objectName: "backStop"
                visible: comingBack.late
                x: 36; width: parent.width - 72
                anchors.bottom: parent.bottom; anchors.bottomMargin: 36
                label: "Dashboard"; onTapped: plane.back = false      // CarPlay stays asked for: ended here, the car would open its own page after the camera or the call, see lent_end()
            }
        }

        Item {
            anchors.fill: parent
            visible: !plane.showing && !plane.back
            MouseArea {                                 // the clock, or the name in full view, held for three seconds: for finding out more about the unit, and so nothing says it here. README.md does
                id: topPress
                objectName: "topPress"
                width: 360; height: 110; visible: !plane.full || plane.page === "home"
                Timer { interval: 3000; running: topPress.pressed; onTriggered: plane.command(5, 1) }
            }
            Text {
                objectName: "clock"
                x: 36; y: 18; visible: !plane.full
                text: Qt.formatTime(plane.now, "hh:mm"); color: T.text; font.pixelSize: 64
            }
            Text {
                objectName: "heading"
                x: 36; y: 28; visible: plane.full && plane.page !== "web"
                text: plane.page === "game" ? "LIGHTS OFF" : "NEMOVIEW"
                color: T.text; font.pixelSize: 38; font.bold: true
            }
            Text {
                objectName: "date"
                x: 36; y: 74; visible: plane.full && plane.page !== "web"; color: T.text2; font.pixelSize: 24
                text: plane.savingText ? plane.savingText : Qt.formatTime(plane.now, "hh:mm") + "   " + Qt.formatDate(plane.now, "dddd d MMMM")
            }
            Item {
                id: board
                x: 36; y: 128; width: parent.width - 72; height: parent.height - y - 36
                visible: plane.full && plane.page === "home"
                property real one: (width - 48) / 4     // four columns, 16 apart
                property real two: one * 2 + 16
                Rectangle {                             // the big one
                    objectName: "carplayTile"
                    property string detail: plane.carplay
                    signal tapped()
                    width: board.two; height: 480; radius: 18; clip: true
                    opacity: enabled ? 1 : 0.6
                    enabled: plane.car > 0
                    gradient: Gradient {
                        GradientStop { position: 0; color: carplayPress.pressed ? T.line : "#060608" }
                        GradientStop { position: 1; color: carplayPress.pressed ? T.line : T.card }
                    }
                    Image { width: parent.width; height: 130; y: parent.height - height - 14; source: "car.png" }
                    Text { x: 24; y: 20; text: "CARPLAY\nFULL VIEW"; color: T.text; font.pixelSize: 38; font.bold: true; lineHeight: 0.9 }
                    Text { x: 24; y: 116; width: parent.width - 44; text: parent.detail; color: T.text2; font.pixelSize: 22; wrapMode: Text.WordWrap }
                    MouseArea { id: carplayPress; anchors.fill: parent; onClicked: parent.tapped() }
                    onTapped: {
                        if (plane.live === 1) { plane.command(2, 0); return }
                        if (plane.live === 3) return
                        if (!plane.large) plane.command(1, 1)
                        plane.command(2, 1)
                    }
                }
                Tile { objectName: "newsTile"; x: board.two + 16; width: board.one; height: 232; name: "News"; picture: "news.png"; onTapped: plane.go("https://www.bbc.co.uk/news") }
                Tile { objectName: "wikiTile"; x: board.two + board.one + 32; width: board.one; height: 232; name: "Wikipedia"; picture: "wiki.png"; onTapped: plane.go("https://en.m.wikipedia.org/wiki/Main_Page") }
                Tile { objectName: "webTile"; x: board.two + 16; y: 248; width: board.two; height: 232; look: "primary"; name: "Browser"; detail: "The web"; picture: "web.png"; onTapped: plane.page = "web" }
                Tile { objectName: "videoTile"; y: 496; width: board.one; height: 196; name: "YouTube"; detail: "Coming soon"; picture: "video.png"; enabled: false; opacity: 0.75 }
                Tile { objectName: "gameTile"; x: board.one + 16; y: 496; width: board.one; height: 196; name: "Lights off"; picture: "game.png"; onTapped: plane.page = "game" }
                Tile {                                  // only says how it stands
                    objectName: "phoneTile"
                    x: board.two + 16; y: 496; width: board.two; height: 196; still: true
                    look: plane.car === 2 ? "light" : "card"; name: "iPhone"; picture: plane.car === 2 ? "phone_dark.png" : "phone.png"
                    detail: plane.car === 2 ? "Connected" : "Not connected"
                }
            }
            Text {
                objectName: "score"
                x: 36; y: 142; width: parent.width - 72; visible: plane.full && plane.page === "game"
                color: T.text2; font.pixelSize: 24
                text: game.won ? "All off after " + game.moves + " taps." : "A tap also turns the lights next to it. Taps: " + game.moves
            }
            Lights {
                id: game
                objectName: "game"
                x: 36; y: 192; width: parent.width - 72; height: 500
                visible: plane.full && plane.page === "game"
            }
            Browser {
                id: browser
                objectName: "browser"
                anchors.fill: parent
                visible: plane.full && plane.page === "web"
                state_: plane.webState; progress: plane.webProgress; typing: plane.webTyping === 1; url: plane.webUrl; title: plane.webTitle
                onCommand: plane.command(what, value)
                onLeaveAsked: plane.page = "home"
            }
            Text {
                x: 40; y: 122; width: parent.width - 80; visible: !plane.full
                color: T.text2; font.pixelSize: 28; wrapMode: Text.WordWrap
                text: plane.savingText ? plane.savingText : plane.live === 3 ? "The iPhone is connecting once more, for full view." : plane.car === 2 ? "The iPhone is connected." : plane.car === -3 ? "Another CarPlay app is still open." : plane.car < 0 ? "This car's CarPlay cannot be used." : "Connect the iPhone for CarPlay."
            }
            Row {
                id: keys
                x: 36; spacing: 16
                anchors.bottom: parent.bottom; anchors.bottomMargin: 36
                Key { objectName: "back"; visible: plane.full && plane.page === "game"; width: (box.width - 72 - 16) / 2; label: "Dashboard"; onTapped: plane.page = "home" }
                Key { objectName: "newGame"; visible: plane.full && plane.page === "game"; width: (box.width - 72 - 16) / 2; label: "New game"; strong: game.won; onTapped: game.begin() }
                Key { objectName: "open"; visible: !plane.full; width: box.width - 72; label: "Open full view"; strong: true; onTapped: plane.fullScreenAsked() }
            }
        }

        Text {
            objectName: "again"
            x: 40; width: parent.width - 80
            anchors.bottom: parent.bottom; anchors.bottomMargin: 36
            visible: plane.showing && plane.large && plane.pictureHeight > 0 && plane.pictureHeight < 600
            color: T.text2; font.pixelSize: 24; wrapMode: Text.WordWrap
            text: "Unplug the iPhone and connect it again for the full size."
        }
        MouseArea { objectName: "touch"; anchors.fill: parent; enabled: plane.showing; onPressed: plane.command(3, 1) }
    }
}
