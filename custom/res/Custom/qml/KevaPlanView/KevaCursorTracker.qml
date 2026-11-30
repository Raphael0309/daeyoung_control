/****************************************************************************
 *
 * Daeyoung Ground Control - Plan view: tracks the mouse over the map for the
 * cursor readout. Hover only: takes no clicks and no wheel, so the map and
 * mission editing work as before.
 *
 ****************************************************************************/

import QtQuick
import QtPositioning

MouseArea {
    property var map
    property var coordinate: QtPositioning.coordinate()

    anchors.fill:       parent
    acceptedButtons:    Qt.NoButton
    hoverEnabled:       true

    onPositionChanged: (mouse) => {
        coordinate = map ? map.toCoordinate(Qt.point(mouse.x, mouse.y), false) : QtPositioning.coordinate()
    }
    onExited: coordinate = QtPositioning.coordinate()
}
