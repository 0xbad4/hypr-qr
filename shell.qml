//@ pragma UseQApplication
import QtQuick
import Quickshell
import qs.components
import qs.services

ShellRoot {
    Decoder { id: qrDecoder }

    Variants {
        model: Quickshell.screens

        Selector {
            required property var modelData
            screen: modelData
            decoder: qrDecoder
        }
    }
}
