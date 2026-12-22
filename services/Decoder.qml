import QtQuick
import Quickshell
import Quickshell.Io

Item {
    id: decoder

    readonly property string dir: Quickshell.env("HYPRQR_DIR")
    property string state_: "idle" // idle | busy | found | empty
    property string result: ""
    property string owner: ""
    property bool closing: false

    // hide the overlays first so input is released, then exit
    function close() {
        closing = true
        Qt.callLater(Qt.quit)
        fallback.start()
    }

    // if Qt.quit() is ignored, end the process
    Timer {
        id: fallback
        interval: 300
        onTriggered: Quickshell.execDetached(["kill", String(Quickshell.processId)])
    }

    function reset() {
        proc.running = false
        state_ = "idle"
        result = ""
    }

    // x, y, w, h are in image pixels
    function decode(screenName, x, y, w, h) {
        reset()
        state_ = "busy"
        proc.command = ["bash", Quickshell.shellPath("scripts/decode.sh"),
            dir + "/" + screenName + ".png", w + "x" + h + "+" + x + "+" + y]
        proc.running = true
    }

    Process {
        id: proc
        stdout: StdioCollector {
            onStreamFinished: {
                if (decoder.state_ !== "busy") return
                decoder.result = text.replace(/\n$/, "")
                decoder.state_ = decoder.result ? "found" : "empty"
            }
        }
    }
}
