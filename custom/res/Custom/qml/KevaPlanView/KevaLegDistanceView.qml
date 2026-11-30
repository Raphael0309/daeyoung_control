/****************************************************************************
 *
 * Daeyoung Ground Control - Plan view: distance of each leg, written in small
 * white text at the middle of the leg (just above the line).
 * Model: MissionController.simpleFlightPathSegments (one entry per leg).
 *
 ****************************************************************************/

import QtQuick
import QtLocation
import QtPositioning

import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools

MapItemView {
    delegate: MapQuickItem {
        id: legLabel

        property var    _c1:    object ? object.coordinate1 : QtPositioning.coordinate()
        property var    _c2:    object ? object.coordinate2 : QtPositioning.coordinate()
        property real   _dist:  (_c1.isValid && _c2.isValid) ? _c1.distanceTo(_c2) : NaN

        function _text(m) {
            return m < 1000 ? m.toFixed(0) + " m" : (m / 1000).toFixed(2) + " km"
        }

        visible:        !isNaN(_dist) && _dist >= 1
        coordinate:     visible ? _c1.atDistanceAndAzimuth(_dist / 2, _c1.azimuthTo(_c2)) : _c1
        anchorPoint.x:  sourceItem.width / 2
        anchorPoint.y:  sourceItem.height + ScreenTools.defaultFontPixelHeight * 0.15
        z:              QGroundControl.zOrderWaypointLines + 2

        sourceItem: QGCLabel {
            text:           isNaN(legLabel._dist) ? "" : legLabel._text(legLabel._dist)
            color:          "white"
            font.pointSize: ScreenTools.smallFontPointSize
            style:          Text.Outline
            styleColor:     "black"
        }
    }
}
