pragma Singleton
import Quickshell
import Quickshell.Io
import QtQuick

// Current weather from Open-Meteo (free, no API key). Refreshes every 15 min.
Singleton {
    id: root

    // ---- edit these ----
    readonly property real latitude: 36.30
    readonly property real longitude: -91.53
    readonly property bool fahrenheit: true
    // --------------------

    property bool ready: false
    property int temp: 0
    property int high: 0
    property int low: 0
    property int code: 0
    property bool isDay: true

    readonly property string unit: fahrenheit ? "F" : "C"
    readonly property string glyph: iconFor(code, isDay)
    readonly property string label: labelFor(code)
    readonly property string url: "https://api.open-meteo.com/v1/forecast?latitude=" + latitude
        + "&longitude=" + longitude
        + "&current=temperature_2m,weather_code,is_day"
        + "&daily=temperature_2m_max,temperature_2m_min&forecast_days=1&timezone=auto"
        + "&temperature_unit=" + (fahrenheit ? "fahrenheit" : "celsius")

    function iconFor(c, day) {
        if (c === 0) return day ? "\ue30d" : "\ue32b";
        if (c <= 2) return day ? "\ue302" : "\ue37e";
        if (c === 3) return "\ue312";
        if (c === 45 || c === 48) return "\ue313";
        if (c >= 71 && c <= 77) return "\ue31a";
        if (c === 85 || c === 86) return "\ue31a";
        if (c >= 95) return "\ue31d";
        return "\ue318";
    }

    function labelFor(c) {
        if (c === 0) return "CLEAR";
        if (c <= 2) return "PARTLY CLOUDY";
        if (c === 3) return "OVERCAST";
        if (c === 45 || c === 48) return "FOG";
        if (c >= 51 && c <= 57) return "DRIZZLE";
        if (c >= 61 && c <= 67) return "RAIN";
        if (c >= 71 && c <= 77) return "SNOW";
        if (c >= 80 && c <= 82) return "SHOWERS";
        if (c === 85 || c === 86) return "SNOW SHOWERS";
        if (c >= 95) return "STORM";
        return "--";
    }

    function parse(t) {
        try {
            const d = JSON.parse(t);
            temp = Math.round(d.current.temperature_2m);
            code = d.current.weather_code;
            isDay = d.current.is_day === 1;
            high = Math.round(d.daily.temperature_2m_max[0]);
            low = Math.round(d.daily.temperature_2m_min[0]);
            ready = true;
        } catch (e) {
            console.log("weather: could not read response");
        }
    }

    Process {
        id: proc
        command: ["curl", "-sf", "--max-time", "10", root.url]
        stdout: StdioCollector {
            onStreamFinished: root.parse(text)
        }
    }

    Timer {
        interval: 900000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: if (!proc.running) proc.running = true
    }
}
