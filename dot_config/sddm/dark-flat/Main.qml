/***************************************************************************
* Copyright (c) 2013 Abdurrahman AVCI <abdurrahmanavci@gmail.com>
* Copyright (c) 2024 Aleksei Bavshin <alebastr@fedoraproject.org>
*
* Permission is hereby granted, free of charge, to any person
* obtaining a copy of this software and associated documentation
* files (the "Software"), to deal in the Software without restriction,
* including without limitation the rights to use, copy, modify, merge,
* publish, distribute, sublicense, and/or sell copies of the Software,
* and to permit persons to whom the Software is furnished to do so,
* subject to the following conditions:
*
* The above copyright notice and this permission notice shall be included
* in all copies or substantial portions of the Software.
*
* THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS
* OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
* FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL
* THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR
* OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE,
* ARISING FROM, OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE
* OR OTHER DEALINGS IN THE SOFTWARE.
*
***************************************************************************/

/*
 * Dark Flat SDDM theme
 *
 * Same visual language as ~/.config/gtklock/style.css:
 *   bg      #0b0b0b    surface #18191a    border  #282a2d
 *   text    #ffffff    muted   #676e7b    focus   #00b0ff
 *   accent  #ff5252    select  #3d1a1a    warning #f0932b
 *
 * Flat dark surfaces, 2px borders, square corners, bold red bottom
 * accent and a blue focus border around the panel (the greeter is
 * always the focused surface, like gtklock's focused monitor).
 * Typography uses Noto Sans Mono, the system-wide fallback from the
 * gtklock font stack; the greeter cannot read user-local fonts.
 */

import QtQuick 2.15
import SddmComponents 2.0
import "components"

Rectangle {
    id: container
    width: 640
    height: 480
    color: "#0b0b0b"

    LayoutMirroring.enabled: Qt.locale().textDirection == Qt.RightToLeft
    LayoutMirroring.childrenInherit: true

    /* Palette from gtklock/style.css */
    property color bgColor: "#0b0b0b"
    property color surfaceColor: "#18191a"
    property color borderColor: "#282a2d"
    property color textColor: "#ffffff"
    property color mutedColor: "#676e7b"
    property color focusColor: "#00b0ff"
    property color accentColor: "#ff5252"
    property color selectColor: "#3d1a1a"
    property color warningColor: "#f0932b"
    property string monoFont: "Noto Sans Mono"

    property date now: new Date()
    property int sessionIndex: session.index

    TextConstants { id: textConstants }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: container.now = new Date()
    }

    Connections {
        target: sddm

        function onLoginSucceeded() {
            errorMessage.color = container.focusColor
            errorMessage.text = textConstants.loginSucceeded
        }
        function onLoginFailed() {
            passwordInput.clear()
            passwordInput.forceInputFocus()
            errorMessage.color = container.warningColor
            errorMessage.text = textConstants.loginFailed
        }
        function onInformationMessage(message) {
            errorMessage.color = container.warningColor
            errorMessage.text = message
        }
    }

    Background {
        id: background
        anchors.fill: parent
        fillMode: Image.PreserveAspectCrop

        property int candidateIndex: 0
        property var backgroundCandidates: [
            "background.png",
            "background.jpg",
            "background.jpeg"
        ]

        function tryNextBackground() {
            while (candidateIndex < backgroundCandidates.length) {
                var candidate = Qt.resolvedUrl(backgroundCandidates[candidateIndex])
                ++candidateIndex
                if (candidate !== source) {
                    source = candidate
                    return
                }
            }
            source = ""
        }

        Component.onCompleted: tryNextBackground()

        onStatusChanged: {
            if (status === Image.Error)
                tryNextBackground()
        }
    }

    Rectangle {
        id: panel
        anchors.centerIn: parent
        width: Math.min(440, container.width - 48)
        height: content.implicitHeight + 60

        color: Qt.rgba(24 / 255, 25 / 255, 26 / 255, 0.94)
        border.width: 2
        border.color: container.focusColor
        radius: 0

        /* gtklock's inset 0 -3px #ff5252 */
        Rectangle {
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.bottom: parent.bottom
            height: 3
            color: container.accentColor
        }

        Column {
            id: content
            anchors.horizontalCenter: parent.horizontalCenter
            y: 28
            width: parent.width - 72
            spacing: 20

            /* Clock and date ------------------------------------------------ */

            Column {
                width: parent.width
                spacing: 2

                Text {
                    width: parent.width
                    text: Qt.formatTime(container.now, "HH:mm")
                    color: container.textColor
                    font.family: container.monoFont
                    font.pixelSize: 68
                    font.bold: true
                    font.letterSpacing: 2
                    horizontalAlignment: Text.AlignHCenter
                }

                Text {
                    width: parent.width
                    text: Qt.formatDate(container.now, "ddd, MMM dd")
                    color: container.mutedColor
                    font.family: container.monoFont
                    font.pixelSize: 15
                    font.letterSpacing: 1
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            /* Username ------------------------------------------------------ */

            Column {
                width: parent.width
                spacing: 6

                Text {
                    text: textConstants.userName
                    color: container.mutedColor
                    font.family: container.monoFont
                    font.pixelSize: 14
                    font.letterSpacing: 1
                }

                FlatInput {
                    id: nameInput
                    width: parent.width
                    text: userModel.lastUser
                    onAccepted: container.login()
                }
            }

            /* Password ------------------------------------------------------ */

            Column {
                width: parent.width
                spacing: 6

                Text {
                    text: textConstants.password
                    color: container.mutedColor
                    font.family: container.monoFont
                    font.pixelSize: 14
                    font.letterSpacing: 1
                }

                FlatInput {
                    id: passwordInput
                    width: parent.width
                    masked: true
                    letterSpacing: 4
                    onAccepted: container.login()
                }

                Text {
                    width: parent.width
                    visible: keyboard.capsLock
                    text: textConstants.capslockWarning
                    color: container.warningColor
                    font.family: container.monoFont
                    font.pixelSize: 11
                    horizontalAlignment: Text.AlignHCenter
                }
            }

            /* Session and keyboard layout ----------------------------------- */

            Row {
                width: parent.width
                spacing: 12
                z: 100

                Column {
                    width: layoutColumn.visible ? (parent.width - parent.spacing) * 0.62
                                               : parent.width
                    spacing: 6

                    Text {
                        text: textConstants.session
                        color: container.mutedColor
                        font.family: container.monoFont
                        font.pixelSize: 14
                        font.letterSpacing: 1
                    }

                    ComboBox {
                        id: session
                        width: parent.width
                        height: 44

                        color: container.bgColor
                        borderColor: container.borderColor
                        focusColor: container.focusColor
                        hoverColor: container.selectColor
                        menuColor: container.surfaceColor
                        textColor: container.textColor
                        borderWidth: 2
                        arrowColor: container.bgColor
                        arrowIcon: ""
                        font.family: container.monoFont
                        font.pixelSize: 14
                        activeFocusOnTab: true

                        model: sessionModel
                        index: sessionModel.lastIndex

                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20 + 2 * session.borderWidth
                            text: "\u25BE"
                            color: container.textColor
                            font.family: container.monoFont
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }
                    }
                }

                Column {
                    id: layoutColumn
                    width: (parent.width - parent.spacing) * 0.38
                    spacing: 6
                    visible: keyboard.enabled && keyboard.layouts.length > 0

                    Text {
                        text: textConstants.layout
                        color: container.mutedColor
                        font.family: container.monoFont
                        font.pixelSize: 14
                        font.letterSpacing: 1
                    }

                    LayoutBox {
                        id: layoutBox
                        width: parent.width
                        height: 44

                        color: container.bgColor
                        borderColor: container.borderColor
                        focusColor: container.focusColor
                        hoverColor: container.selectColor
                        menuColor: container.surfaceColor
                        textColor: container.textColor
                        borderWidth: 2
                        arrowColor: container.bgColor
                        arrowIcon: ""
                        font.family: container.monoFont
                        font.pixelSize: 14
                        activeFocusOnTab: true

                        Text {
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: 20 + 2 * layoutBox.borderWidth
                            text: "\u25BE"
                            color: container.textColor
                            font.family: container.monoFont
                            font.pixelSize: 14
                            horizontalAlignment: Text.AlignHCenter
                            verticalAlignment: Text.AlignVCenter
                        }

                        rowDelegate: Rectangle {
                            color: "transparent"

                            Image {
                                id: flag
                                source: "/usr/share/sddm/flags/%1.png".arg(modelItem ? modelItem.modelData.shortName : "zz")
                                anchors.margins: 4
                                fillMode: Image.PreserveAspectFit
                                anchors.left: parent.left
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                            }

                            Text {
                                anchors.margins: 4
                                anchors.left: flag.right
                                anchors.top: parent.top
                                anchors.bottom: parent.bottom
                                verticalAlignment: Text.AlignVCenter
                                text: modelItem ? modelItem.modelData.shortName : "zz"
                                color: "#ffffff"
                                font.family: "Noto Sans Mono"
                                font.pixelSize: 14
                            }
                        }
                    }
                }
            }

            /* Feedback ------------------------------------------------------ */

            Text {
                id: errorMessage
                width: parent.width
                text: textConstants.prompt
                color: container.mutedColor
                font.family: container.monoFont
                font.pixelSize: 13
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
            }

            /* Actions ------------------------------------------------------- */

            Row {
                width: parent.width
                spacing: 8

                FlatButton {
                    id: loginButton
                    width: (parent.width - 2 * parent.spacing) / 3
                    height: 42
                    text: textConstants.login
                    onClicked: container.login()
                }

                FlatButton {
                    id: rebootButton
                    width: loginButton.width
                    height: 42
                    text: textConstants.reboot
                    onClicked: sddm.reboot()
                }

                FlatButton {
                    id: shutdownButton
                    width: loginButton.width
                    height: 42
                    text: textConstants.shutdown
                    onClicked: sddm.powerOff()
                }
            }
        }
    }

    function login() {
        sddm.login(nameInput.text, passwordInput.text, sessionIndex)
    }

    Component.onCompleted: {
        if (nameInput.text == "")
            nameInput.forceInputFocus()
        else
            passwordInput.forceInputFocus()
    }
}
