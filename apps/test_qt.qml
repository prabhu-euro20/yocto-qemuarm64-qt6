import QtQuick

Window {
    width: 400
    height: 300
    visible: true
    color: "#1a1a2e"

    Rectangle {
        anchors.fill: parent
        color: "#1a1a2e"

        Text {
            anchors.centerIn: parent
            text: "Qt6 Engine Active!"
            color: "#00ecff"
            font.pixelSize: 24
            font.bold: true
        }
    }
}
