pragma Singleton
import Quickshell
import Quickshell.Services.Pipewire
import QtQuick

// Default output volume/mute and default input (mic) volume.
Singleton {
    id: root

    readonly property var sink: Pipewire.defaultAudioSink
    readonly property var source: Pipewire.defaultAudioSource
    readonly property real volume: sink?.audio ? sink.audio.volume : 0
    readonly property bool muted: sink?.audio ? sink.audio.muted : true
    readonly property real micVolume: source?.audio ? source.audio.volume : 0

    function change(delta) {
        if (!sink?.audio) return;
        sink.audio.volume = Math.max(0, Math.min(1.0, sink.audio.volume + delta));
    }

    function setVolume(v) {
        if (!sink?.audio) return;
        if (sink.audio.muted && v > 0) sink.audio.muted = false;
        sink.audio.volume = Math.max(0, Math.min(1.0, v));
    }

    function setMicVolume(v) {
        if (source?.audio) source.audio.volume = Math.max(0, Math.min(1.0, v));
    }

    function toggleMute() {
        if (sink?.audio) sink.audio.muted = !sink.audio.muted;
    }

    PwObjectTracker {
        objects: [root.sink, root.source].filter(o => o)
    }
}
