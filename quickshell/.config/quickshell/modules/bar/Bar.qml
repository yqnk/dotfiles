import "components"
import "../../utils"

import Quickshell
import Quickshell.Wayland
import QtQuick

Variants {
    model: Quickshell.screens
    PanelWindow {
        id: panelWindow
        property var modelData
        screen: modelData

        // Layer surfaces get no keyboard by default, so popups never saw
        // Escape. Take on-demand focus only while a popup is open.
        WlrLayershell.keyboardFocus: PopupState.anyOpen ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None

        anchors.top: true
        anchors.left: true
        anchors.right: true
        // The surface never moves while animating (each move is a compositor
        // round trip and stutters): it snaps in, then background and content
        // fade in; hiding runs the reverse and snaps it away at the end.
        implicitHeight: bar.height
        margins.top: collapsed ? -(bar.height - hotStrip.height) : 0
        property bool collapsed: false
        property real bgLevel: 1
        property real contentLevel: 1

        onShownChanged: shown ? (hideAnim.stop(), showAnim.start()) : (showAnim.stop(), hideAnim.start())

        SequentialAnimation {
            id: showAnim
            PropertyAction { target: panelWindow; property: "collapsed"; value: false }
            NumberAnimation { target: panelWindow; property: "bgLevel"; to: 1; duration: 140; easing.type: Easing.OutQuad }
            NumberAnimation { target: panelWindow; property: "contentLevel"; to: 1; duration: 220; easing.type: Easing.OutCubic }
        }

        SequentialAnimation {
            id: hideAnim
            NumberAnimation { target: panelWindow; property: "contentLevel"; to: 0; duration: 160; easing.type: Easing.InCubic }
            NumberAnimation { target: panelWindow; property: "bgLevel"; to: 0; duration: 140; easing.type: Easing.InQuad }
            PropertyAction { target: panelWindow; property: "collapsed"; value: true }
        }

        // Auto-hide: the bar floats over windows and slides away after the
        // mouse leaves; a thin strip at the top edge brings it back.
        exclusiveZone: 0
        color: "transparent"

        property bool shown: true
        readonly property bool keepOpen: hover.hovered || PopupState.anyOpen
        onKeepOpenChanged: keepOpen ? (shown = true, hideTimer.stop()) : hideTimer.restart()
        Component.onCompleted: hideTimer.start()

        Timer {
            id: hideTimer
            interval: 10000
            onTriggered: panelWindow.shown = false
        }

        // While hidden, only this strip takes input, so clicks fall through.
        mask: Region { item: panelWindow.shown ? bar : hotStrip }

        Item {
            id: hotStrip
            anchors.bottom: parent.bottom
            width: parent.width
            height: 2
        }

        HoverHandler { id: hover }

        Rectangle {
            id: bar
            width: parent.width
            height: 28
            color: Colors.withAlpha("#070f10", 0.75 * panelWindow.bgLevel)

            Item {
                width: parent.width
                height: parent.height
                y: -6 * (1 - panelWindow.contentLevel)
                opacity: panelWindow.contentLevel

                Left {}

                Middle {
                    anchors.centerIn: parent
                    barWindow: panelWindow
                }

                Right {
                    barWindow: panelWindow
                }
            }
        }
    }
}
