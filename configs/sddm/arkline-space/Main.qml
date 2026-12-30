import QtQuick

Rectangle {
    id: root
    width: 1920
    height: 1080
    color: "#1e1e2e"

    property real s: Math.min(width / 1920, height / 1080)
    property bool failed: false
    property bool busy: false
    property int attempts: 0
    property int session: sessionModel.lastIndex
    property date now: new Date()
    property string mono: "JetBrainsMono Nerd Font"
    property string user: userModel.lastUser

    function login() {
        if (password.text.length === 0 || busy) return
        busy = true
        failed = false
        sddm.login(root.user, password.text, root.session)
    }

    Connections {
        target: sddm
        function onLoginSucceeded() { root.busy = true }
        function onLoginFailed() {
            root.busy = false
            root.failed = true
            root.attempts += 1
            password.text = ""
            password.forceActiveFocus()
            shake.restart()
        }
    }

    Timer { interval: 1000; running: true; repeat: true; onTriggered: root.now = new Date() }

    // Имя пользователя, если SDDM ещё никого не запомнил
    Repeater {
        model: userModel
        delegate: Item {
            Component.onCompleted: if (index === 0 && root.user === "") root.user = model.name
        }
    }
    // Названия сессий
    Repeater {
        id: sessions
        model: sessionModel
        delegate: Item { property string title: model.name }
    }

    Image {
        anchors.fill: parent
        source: config.background
        fillMode: Image.PreserveAspectCrop
    }

    Item {
        anchors.centerIn: parent
        width: 1920
        height: 1080
        scale: root.s

        // Стеклянная карточка
        Rectangle {
            id: card
            width: 440
            height: 600
            x: (parent.width - width) / 2
            y: (parent.height - height) / 2 + 20
            radius: 32
            color: Qt.rgba(30/255, 30/255, 46/255, 0.72)
            border.width: 2
            border.color: root.failed ? "#f38ba8" : Qt.rgba(203/255, 166/255, 247/255, 0.45)

            SequentialAnimation {
                id: shake
                property real home: (1920 - card.width) / 2
                NumberAnimation { target: card; property: "x"; to: shake.home - 16; duration: 50 }
                NumberAnimation { target: card; property: "x"; to: shake.home + 16; duration: 80 }
                NumberAnimation { target: card; property: "x"; to: shake.home - 8; duration: 70 }
                NumberAnimation { target: card; property: "x"; to: shake.home; duration: 60 }
            }

            component Line: Text {
                anchors.horizontalCenter: parent.horizontalCenter
                font.family: root.mono
                color: "#cdd6f4"
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 53
                width: 124; height: 124; radius: 62
                color: root.failed ? "#f38ba8" : "#cba6f7"
                Text {
                    anchors.centerIn: parent
                    text: root.failed ? "󰀅" : "󰀄"
                    font.family: root.mono
                    font.pixelSize: 68
                    color: "#11111b"
                }
            }

            Line { y: 196; text: root.user; font.pixelSize: 27; font.bold: true
                   color: root.failed ? "#f38ba8" : "#cdd6f4" }
            Line { y: 250; text: Qt.formatTime(root.now, "HH:mm"); font.pixelSize: 85; font.weight: Font.ExtraBold }
            Line { y: 358; font.pixelSize: 19; color: "#a6adc8"
                   text: Qt.locale("ru_RU").toString(root.now, "dddd, d MMMM") }

            // Поле пароля с градиентной рамкой
            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                y: 422
                width: 340; height: 56; radius: 16
                gradient: Gradient {
                    orientation: Gradient.Horizontal
                    GradientStop { position: 0; color: root.failed ? "#f38ba8" : keyboard.capsLock ? "#f9e2af" : "#cba6f7" }
                    GradientStop { position: 1; color: root.failed ? "#fab387" : keyboard.capsLock ? "#f9e2af" : "#74c7ec" }
                }
                Rectangle {
                    anchors.fill: parent
                    anchors.margins: 2
                    radius: 14
                    color: "#1e1e2e"

                    TextInput {
                        id: password
                        anchors.fill: parent
                        anchors.leftMargin: 18
                        anchors.rightMargin: 18
                        verticalAlignment: TextInput.AlignVCenter
                        horizontalAlignment: TextInput.AlignHCenter
                        echoMode: TextInput.Password
                        passwordCharacter: "●"
                        font.family: root.mono
                        font.pixelSize: 16
                        font.letterSpacing: 4
                        color: "#cdd6f4"
                        clip: true
                        focus: true
                        readOnly: root.busy
                        cursorVisible: false
                        cursorDelegate: Item {}
                        onTextEdited: root.failed = false
                        onAccepted: root.login()
                        Keys.onEscapePressed: text = ""
                    }
                    Text {
                        anchors.centerIn: parent
                        visible: password.text.length === 0
                        text: root.failed ? "󰅖  Неверный пароль" : "󰌾  Введите пароль..."
                        font.family: root.mono
                        font.pixelSize: 17
                        font.bold: root.failed
                        color: root.failed ? "#f38ba8" : "#a6adc8"
                    }
                }
            }

            Line { y: 494; visible: root.attempts > 0; font.pixelSize: 15; color: "#f38ba8"
                   text: "Неудачных попыток: " + root.attempts }
            Line { y: 522; visible: keyboard.capsLock; font.pixelSize: 16; font.bold: true; color: "#f9e2af"
                   text: "󰪛  Включён Caps Lock" }
            Line {
                y: 558; font.pixelSize: 16; color: "#a6adc8"
                text: "󰌌  " + (keyboard.layouts.length > 0 ? keyboard.layouts[keyboard.currentLayout].shortName.toUpperCase() : "US")
                MouseArea {
                    anchors.fill: parent
                    anchors.margins: -8
                    cursorShape: Qt.PointingHandCursor
                    onClicked: if (keyboard.layouts.length > 1)
                        keyboard.currentLayout = (keyboard.currentLayout + 1) % keyboard.layouts.length
                }
            }
        }
    }

    // Выбор сессии (слева снизу), клик переключает
    Text {
        anchors { left: parent.left; bottom: parent.bottom; margins: 30 }
        text: "󰍹  " + (sessions.count > 0 && sessions.itemAt(root.session) ? sessions.itemAt(root.session).title : "")
        font.family: root.mono
        font.pixelSize: 16 * root.s
        color: "#cdd6f4"
        MouseArea {
            anchors.fill: parent
            anchors.margins: -8
            cursorShape: Qt.PointingHandCursor
            onClicked: root.session = (root.session + 1) % sessions.count
        }
    }

    // Питание (справа снизу)
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: 30 }
        spacing: 16 * root.s
        component Power: Rectangle {
            property string icon
            property color tint: "#cdd6f4"
            signal clicked()
            width: 52 * root.s; height: width; radius: width / 2
            color: area.containsMouse ? "#45475a" : Qt.rgba(30/255, 30/255, 46/255, 0.72)
            Text { anchors.centerIn: parent; text: parent.icon; color: parent.tint
                   font.family: root.mono; font.pixelSize: 24 * root.s }
            MouseArea { id: area; anchors.fill: parent; hoverEnabled: true
                        cursorShape: Qt.PointingHandCursor; onClicked: parent.clicked() }
        }
        Power { icon: "󰤄"; visible: sddm.canSuspend; onClicked: sddm.suspend() }
        Power { icon: "󰜉"; visible: sddm.canReboot; onClicked: sddm.reboot() }
        Power { icon: "󰐥"; tint: "#f38ba8"; visible: sddm.canPowerOff; onClicked: sddm.powerOff() }
    }

    Component.onCompleted: password.forceActiveFocus()
}
