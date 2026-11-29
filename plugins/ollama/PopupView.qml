import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "../../theme"
import "../../services"

ColumnLayout {
    spacing: 10

    RowLayout {
        Layout.fillWidth: true
        Text {
            text: "MODEL // " + Ollama.model.toUpperCase()
            color: Theme.muted
            font.family: Theme.mono
            font.pixelSize: 11
            Layout.fillWidth: true
        }
        Text {
            text: Ollama.busy ? "STREAMING" : "READY"
            color: Ollama.busy ? Theme.green : Theme.cyan
            font.family: Theme.mono
            font.pixelSize: 11
            font.bold: true
        }
    }

    Rectangle {
        Layout.fillWidth: true
        Layout.fillHeight: true
        radius: 8
        color: Theme.bg
        border.width: 1
        border.color: Theme.line

        ScrollView {
            anchors.fill: parent
            anchors.margins: 10
            clip: true

            TextArea {
                readOnly: true
                wrapMode: TextEdit.Wrap
                selectByMouse: true
                text: Ollama.errorText !== ""
                      ? Ollama.errorText
                      : (Ollama.responseText || "Awaiting prompt on 127.0.0.1:11434...")
                color: Ollama.errorText !== "" ? Theme.red : Theme.fg
                font.family: Theme.mono
                font.pixelSize: Theme.fontSize
                background: null
            }
        }
    }

    RowLayout {
        Layout.fillWidth: true
        spacing: 8

        TextField {
            id: promptInput
            Layout.fillWidth: true
            placeholderText: "Enter prompt..."
            placeholderTextColor: Theme.muted
            color: Theme.fg
            font.family: Theme.mono
            font.pixelSize: Theme.fontSize
            focus: true
            background: Rectangle {
                radius: 8
                color: Theme.bg
                border.width: 1
                border.color: promptInput.activeFocus ? Theme.magenta : Theme.line
            }
            onAccepted: {
                Ollama.ask(text);
                text = "";
            }
        }

        Rectangle {
            Layout.preferredWidth: 64
            Layout.preferredHeight: 34
            radius: 8
            color: Ollama.busy ? Theme.red : Theme.magenta

            Text {
                anchors.centerIn: parent
                text: Ollama.busy ? "STOP" : "SEND"
                color: Theme.onAccent
                font.family: Theme.mono
                font.pixelSize: 11
                font.bold: true
            }

            MouseArea {
                anchors.fill: parent
                onClicked: {
                    if (Ollama.busy) {
                        Ollama.stop();
                    } else {
                        Ollama.ask(promptInput.text);
                        promptInput.text = "";
                    }
                }
            }
        }
    }
}
