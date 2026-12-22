import QtQuick
import Quickshell
import Quickshell.Wayland
import qs
import qs.services

PanelWindow {
    id: win

    property Decoder decoder
    property point origin
    property rect sel: Qt.rect(0, 0, 0, 0)
    readonly property bool hasSel: sel.width > 4 && sel.height > 4

    visible: !decoder.closing
    anchors { top: true; bottom: true; left: true; right: true }
    exclusionMode: ExclusionMode.Ignore
    color: "transparent"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.namespace: "hyprqr"
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

    // only one monitor keeps a selection
    Connections {
        target: win.decoder
        function onOwnerChanged() {
            if (win.decoder.owner !== win.screen.name) win.sel = Qt.rect(0, 0, 0, 0)
        }
    }

    // frozen frame taken before the overlay opened
    Image {
        id: frame
        anchors.fill: parent
        source: "file://" + win.decoder.dir + "/" + win.screen.name + ".png"
        cache: false
    }

    // dim everything except the selection (four strips)
    component Shade: Rectangle { color: Theme.shade }
    Shade { width: parent.width; height: win.hasSel ? win.sel.y : parent.height }
    Shade { visible: win.hasSel; y: win.sel.y + win.sel.height; width: parent.width; height: parent.height - y }
    Shade { visible: win.hasSel; y: win.sel.y; width: win.sel.x; height: win.sel.height }
    Shade { visible: win.hasSel; x: win.sel.x + win.sel.width; y: win.sel.y; width: parent.width - x; height: win.sel.height }

    Rectangle {
        visible: win.hasSel
        x: win.sel.x; y: win.sel.y; width: win.sel.width; height: win.sel.height
        color: "transparent"
        border { width: 1; color: Theme.accent }
    }

    // corner brackets, echoing a QR code's finder squares
    Repeater {
        model: 4
        Item {
            required property int index
            readonly property bool r: index % 2 === 1
            readonly property bool b: index > 1
            readonly property int len: Math.min(22, win.sel.width / 3, win.sel.height / 3)
            visible: win.hasSel
            x: win.sel.x + (r ? win.sel.width - len : 0)
            y: win.sel.y + (b ? win.sel.height - len : 0)
            width: len; height: len
            Rectangle { width: parent.width; height: 4; y: parent.b ? parent.height - 4 : 0; color: Theme.accent }
            Rectangle { height: parent.height; width: 4; x: parent.r ? parent.width - 4 : 0; color: Theme.accent }
        }
    }

    MouseArea {
        anchors.fill: parent
        cursorShape: Qt.CrossCursor
        acceptedButtons: Qt.LeftButton | Qt.RightButton
        onPressed: e => {
            if (e.button === Qt.RightButton) return win.decoder.close()
            console.log("press", win.screen.name, e.x, e.y)
            win.decoder.reset()
            win.decoder.owner = win.screen.name
            win.origin = Qt.point(e.x, e.y)
            win.sel = Qt.rect(e.x, e.y, 0, 0)
        }
        onPositionChanged: e => {
            if (!(pressedButtons & Qt.LeftButton)) return
            const x = Math.max(0, Math.min(e.x, width))
            const y = Math.max(0, Math.min(e.y, height))
            win.sel = Qt.rect(Math.min(x, win.origin.x), Math.min(y, win.origin.y),
                Math.abs(x - win.origin.x), Math.abs(y - win.origin.y))
        }
        onReleased: e => {
            console.log("release", win.sel.width, win.sel.height)
            if (e.button !== Qt.LeftButton || !win.hasSel) return
            // logical -> physical pixels (handles fractional scaling)
            const s = frame.sourceSize.width / frame.width
            win.decoder.decode(win.screen.name, Math.round(win.sel.x * s), Math.round(win.sel.y * s),
                Math.round(win.sel.width * s), Math.round(win.sel.height * s))
        }
    }

    ResultCard {
        decoder: win.decoder
        visible: win.hasSel && win.decoder.state_ !== "idle"
        x: Math.max(12, Math.min(win.sel.x, win.width - width - 12))
        y: {
            const below = win.sel.y + win.sel.height + 12
            if (below + height < win.height) return below
            return Math.max(12, win.sel.y - height - 12)
        }
    }

    Item {
        focus: true
        Component.onCompleted: forceActiveFocus()
        Keys.onEscapePressed: win.decoder.close()
        Keys.onPressed: e => {
            if (win.decoder.state_ !== "found") return
            if (e.key === Qt.Key_C || e.key === Qt.Key_Return) {
                Quickshell.execDetached(["wl-copy", "--", win.decoder.result])
                win.decoder.close()
            }
        }
    }
}
