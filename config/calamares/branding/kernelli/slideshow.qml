import QtQuick 2.15;
import QtQuick.Controls 2.15;
import QtQuick.Layouts 1.15;
import QtQuick.Window 2.15;

Rectangle {
    id: presentation
    color: "#101528"

    Image {
        id: background
        source: "slide.png"
        fillMode: Image.PreserveAspectCrop
        anchors.fill: parent
        opacity: 0.55
    }

    Rectangle {
        color: Qt.rgba(0.06, 0.09, 0.2, 0.7)
        anchors.horizontalCenter: parent.horizontalCenter
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width * 0.62
        height: parent.height * 0.5
        radius: 16

        Column {
            anchors.centerIn: parent
            spacing: 24

            Image {
                source: "logo.png"
                anchors.horizontalCenter: parent.horizontalCenter
                width: 128; height: 128
                fillMode: Image.PreserveAspectFit
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Добро пожаловать в Kernelli OS")
                color: "#ffffff"
                font.pointSize: 20
                font.bold: true
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter
                text: qsTr("Быстрая и компактная система на базе Debian<br/>с обновлениями прямо из меню «Настройки».<br/>Установка займёт несколько минут.")
                color: "#c8d4ff"
                font.pointSize: 13
                horizontalAlignment: Text.AlignHCenter
            }
        }
    }
}
