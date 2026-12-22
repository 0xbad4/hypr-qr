import QtQuick
import Quickshell
import qs
import qs.services

Rectangle {
    id: card

    property Decoder decoder
    readonly property bool found: decoder.state_ === "found"
    // only web links get an Open button
    readonly property bool isLink: found && /^https?:\/\/\S+$/i.test(decoder.result)

    width: 380
    height: col.implicitHeight + 28
    radius: Theme.radius
    color: Theme.surface

    // swallow clicks so they don't start a new selection
    MouseArea { anchors.fill: parent }

    component Button: Rectangle {
        property alias label: t.text
        signal clicked()
        width: t.implicitWidth + 28; height: 32; radius: 6
        color: m.containsMouse ? Theme.accent : Theme.raised
        Text { id: t; anchors.centerIn: parent; color: m.containsMouse ? Theme.surface : Theme.text }
        MouseArea { id: m; anchors.fill: parent; hoverEnabled: true; onClicked: parent.clicked() }
    }

    Column {
        id: col
        x: 14; y: 14
        width: parent.width - 28
        spacing: 12

        Text {
            width: parent.width
            text: card.found ? card.decoder.result
                : card.decoder.state_ === "busy" ? "Reading…"
                : "No QR code found. Drag a slightly larger area."
            textFormat: Text.PlainText
            wrapMode: Text.WrapAnywhere
            maximumLineCount: 8
            elide: Text.ElideRight
            color: card.found ? Theme.text : Theme.muted
            font.pixelSize: 14
        }

        Row {
            visible: card.found
            spacing: 8
            Button {
                label: "Copy"
                onClicked: {
                    Quickshell.execDetached(["wl-copy", "--", card.decoder.result])
                    card.decoder.close()
                }
            }
            Button {
                visible: card.isLink
                label: "Open link"
                onClicked: {
                    Quickshell.execDetached(["xdg-open", card.decoder.result])
                    card.decoder.close()
                }
            }
            Button { label: "Close"; onClicked: card.decoder.close() }
        }
    }
}
