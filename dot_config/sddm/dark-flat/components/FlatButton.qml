import QtQuick 2.15

/*
 * Part of the Dark Flat SDDM theme. MIT licensed; see Main.qml.
 *
 * Flat button matching gtklock's #unlock-button:
 *   background #282a2d, square corners, bold white label.
 *   Hover  -> #3d1a1a with a 3px #ff5252 bottom accent.
 *   Pressed -> solid #ff5252.
 * Keyboard focus gets the #00b0ff outline.
 */

Rectangle {
    id: button

    property alias text: label.text

    property color baseColor: "#282a2d"
    property color hoverColor: "#3d1a1a"
    property color activeColor: "#ff5252"
    property color disabledColor: "#18191a"
    property color textColor: "#ffffff"
    property color disabledTextColor: "#676e7b"
    property color accentColor: "#ff5252"
    property color focusColor: "#00b0ff"

    property bool spaceDown: false
    property bool hovered: mouseArea.containsMouse
    property bool isDown: mouseArea.pressed || spaceDown

    signal clicked()

    implicitWidth: label.implicitWidth + 40
    implicitHeight: 42
    radius: 0

    activeFocusOnTab: true

    border.width: button.enabled && button.activeFocus ? 2 : 0
    border.color: button.focusColor

    color: !button.enabled ? button.disabledColor
         : button.isDown ? button.activeColor
         : (button.hovered || button.activeFocus) ? button.hoverColor
         : button.baseColor

    Rectangle {
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: button.border.width
        anchors.rightMargin: button.border.width
        anchors.bottomMargin: button.border.width
        height: 3
        color: button.accentColor
        visible: button.enabled && !button.isDown
                 && (button.hovered || button.activeFocus)
    }

    Text {
        id: label
        anchors.centerIn: parent
        width: Math.min(implicitWidth, button.width - 16)
        color: button.enabled ? button.textColor : button.disabledTextColor
        font.family: "Noto Sans Mono"
        font.pixelSize: 14
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
        elide: Text.ElideRight
    }

    MouseArea {
        id: mouseArea
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: {
            button.forceActiveFocus()
            button.clicked()
        }
    }

    Keys.onPressed: function (event) {
        if (event.key === Qt.Key_Space && !event.isAutoRepeat) {
            button.spaceDown = true
            event.accepted = true
        } else if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && !event.isAutoRepeat) {
            button.clicked()
            event.accepted = true
        }
    }

    Keys.onReleased: function (event) {
        if (event.key === Qt.Key_Space && !event.isAutoRepeat) {
            button.spaceDown = false
            button.clicked()
            event.accepted = true
        }
    }
}
