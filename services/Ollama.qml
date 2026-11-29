pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root

    property string model: "gemma4:e2b"
    property string responseText: ""
    property string lastPrompt: ""
    property string errorText: ""
    property bool busy: false

    function ask(promptText: string): void {
        const clean = promptText.trim();
        if (!clean || root.busy) return;

        root.lastPrompt = clean;
        root.responseText = "";
        root.errorText = "";
        root.busy = true;

        const payload = JSON.stringify({
            model: root.model,
            prompt: clean,
            stream: true
        });

        proc.command = [
            "curl", "-sN", "http://127.0.0",
            "-H", "Content-Type: application/json",
            "-d", payload
        ];
        proc.running = true;
    }

    function stop(): void {
        proc.running = false;
        root.busy = false;
    }

    Process {
        id: proc
        stdout: SplitParser {
            onRead: line => {
                if (!line.trim()) return;
                try {
                    const msg = JSON.parse(line);
                    if (msg.error) {
                        root.errorText = msg.error;
                        root.busy = false;
                    } else {
                        if (msg.response) root.responseText += msg.response;
                        if (msg.done) root.busy = false;
                    }
                } catch (e) {}
            }
        }
        onExited: code => {
            if (code !== 0 && root.busy) {
                root.errorText = "OFFLINE // Unable to reach 127.0.0.1:11434";
            }
            root.busy = false;
        }
    }
}
