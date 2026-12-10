import QtQuick 2.15

/*
 * Part of the Dark Flat SDDM theme. MIT licensed; see Main.qml.
 *
 * Flat dark text field styled after gtklock's #input-field:
 *   background #0b0b0b, 2px #282a2d border, square corners,
 *   white text, #3d1a1a selection and a #ff5252 caret.
 * The border turns #00b0ff while the field has focus.
 */

Item {
    id: root

    property alias text: input.text
    property bool masked: false
    property real letterSpacing: 0

    property color backgroundColor: "#0b0b0b"
    property color borderColor: "#282a2d"
    property color focusColor: "#00b0ff"
    property color textColor: "#ffffff"
    property color selectionColor: "#3d1a1a"
    property color caretColor: "#ff5252"
    property int borderWidth: 2

    signal accepted()

    implicitHeight: 44

    function forceInputFocus() {
        input.forceActiveFocus()
    }

    function clear() {
        input.text = ""
    }

    Rectangle {
        anchors.fill: parent
        color: root.backgroundColor
        radius: 0
        border.width: root.borderWidth
        border.color: input.activeFocus ? root.focusColor : root.borderColor

        MouseArea {
            anchors.fill: parent
            cursorShape: Qt.IBeamCursor
            onClicked: input.forceActiveFocus()
        }

        TextInput {
            id: input
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12

            verticalAlignment: TextInput.AlignVCenter
            color: root.textColor
            selectionColor: root.selectionColor
            selectedTextColor: root.textColor
            clip: true

            activeFocusOnTab: true
            selectByMouse: true
            echoMode: root.masked ? TextInput.Password : TextInput.Normal
            passwordCharacter: "\u25cf"

            font.family: "Noto Sans Mono"
            font.pixelSize: 14
            font.letterSpacing: root.letterSpacing

            cursorDelegate: Rectangle {
                width: 2
                color: root.caretColor
            }

            onAccepted: root.accepted()
        }
    }
}
