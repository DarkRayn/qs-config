import QtQuick

// Small HUD corner bracket.
Item {
    id: root
    property bool rightSide: false
    property bool bottomSide: false
    property color tint: "white"
    width: 9
    height: 9

    Rectangle { x: 0; y: root.bottomSide ? 8 : 0; width: 9; height: 1; color: root.tint }
    Rectangle { x: root.rightSide ? 8 : 0; y: 0; width: 1; height: 9; color: root.tint }
}
