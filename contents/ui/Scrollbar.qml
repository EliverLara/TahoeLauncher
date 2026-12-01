import QtQuick
import QtQuick.Window
import QtQuick.Controls.Basic
import org.kde.plasma.plasmoid

ScrollBar {
    id: control
    z: 2
    implicitWidth: 12
    padding: 0
    hoverEnabled: true

    // When enabled the scrollbar stays visible for as long as the content overflows.
    readonly property bool alwaysShow: Plasmoid.configuration.alwaysShowScrollbar

    // How long the scrollbar stays visible after the last scroll movement.
    property int hideDelay: 1000

    // Set while scrolling, and kept for `hideDelay` after it stops.
    property bool shown: false

    // The scrollbar must not fade out while it is being dragged, nor while the
    // pointer rests on it. Hovering only counts once it is already visible, so
    // moving the pointer over the hidden scrollbar does not reveal it.
    readonly property bool held: control.pressed || (control.hovered && control.shown)

    readonly property bool windowVisible: Window.window !== null && Window.window.visible

    // Nothing to scroll: never show, whatever the setting says.
    readonly property bool indicatorVisible: control.size < 1.0
        && (control.alwaysShow || control.policy === ScrollBar.AlwaysOn || control.shown)

    function flash() {
        // The views reset their position while the launcher is closed.
        if (!control.windowVisible) {
            return
        }
        control.shown = true
        if (!control.held) {
            hideTimer.restart()
        }
    }

    // Any movement counts, whether it comes from the wheel, the keyboard or a drag.
    onPositionChanged: control.flash()

    onHeldChanged: {
        if (control.held) {
            hideTimer.stop()
            control.shown = true
        } else if (control.shown) {
            hideTimer.restart()
        }
    }

    onWindowVisibleChanged: {
        if (!control.windowVisible) {
            hideTimer.stop()
            control.shown = false
        }
    }

    Timer {
        id: hideTimer
        interval: control.hideDelay
        onTriggered: control.shown = false
    }

    contentItem: Rectangle {
        implicitWidth: 10
        implicitHeight: 100
        radius: width / 2
        color: control.pressed ?  main.textColor : main.dimmedTextColor
        opacity: control.indicatorVisible ? 0.75 : 0

        // Animate the changes in opacity (default duration is 250 ms).
        Behavior on opacity {
            NumberAnimation {}
        }
    }


    background: Rectangle{
        // The color stays constant so the track fades together with the handle
        // instead of disappearing at once.
        color: main.contrastBgColor
        opacity: control.indicatorVisible ? 1 : 0

        // Animate the changes in opacity (default duration is 250 ms).
        Behavior on opacity {
            NumberAnimation {}
        }
        radius: width / 2
    }
}
