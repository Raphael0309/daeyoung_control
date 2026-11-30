/****************************************************************************
 *
 * Daeyoung Ground Control - Plan view cursor readout (Mission Planner style),
 * bottom right of the map, left of the mission list: latitude / longitude, MGRS and terrain height
 * (AMSL, QGC terrain service: needs a network connection or cached tiles).
 *
 ****************************************************************************/

import QtQuick

import QGroundControl
import QGroundControl.Controls
import QGroundControl.ScreenTools
import QtPositioning

Rectangle {
    id: root

    property var coordinate     // from KevaCursorTracker

    readonly property var   _kc:        QGroundControl.corePlugin.kevaColors
    readonly property bool  _valid:     coordinate !== undefined && coordinate.isValid
    readonly property real  _terrain:   QGroundControl.corePlugin.kevaCursorTerrain
    readonly property real  _pad:       ScreenTools.defaultFontPixelWidth * 0.75
    readonly property real  _valueW:    valueMetrics.width     // fixed value column: the panel does not jump

    TextMetrics {
        id:             valueMetrics
        font.pointSize: ScreenTools.smallFontPointSize
        font.family:    ScreenTools.normalFontFamily
        text:           "00S XX 00000 00000"
    }

    onCoordinateChanged: QGroundControl.corePlugin.kevaRequestTerrain(_valid ? coordinate : QtPositioning.coordinate())

    width:          grid.width + _pad * 2
    height:         grid.height + _pad * 2
    radius:         ScreenTools.defaultFontPixelHeight / 6
    color:          Qt.rgba(0, 0, 0, 0.75)
    border.color:   _kc.border
    border.width:   1

    Grid {
        id:                 grid
        anchors.centerIn:   parent
        columns:            2
        columnSpacing:      root._pad
        rowSpacing:         0

        QGCLabel { text: qsTr("Lat");     color: root._kc.deepSkyBlue; font.pointSize: ScreenTools.smallFontPointSize }
        QGCLabel { text: root._valid ? root.coordinate.latitude.toFixed(7) : "--";  color: root._kc.white; font.pointSize: ScreenTools.smallFontPointSize; width: root._valueW }
        QGCLabel { text: qsTr("Lon");     color: root._kc.deepSkyBlue; font.pointSize: ScreenTools.smallFontPointSize }
        QGCLabel { text: root._valid ? root.coordinate.longitude.toFixed(7) : "--"; color: root._kc.white; font.pointSize: ScreenTools.smallFontPointSize; width: root._valueW }
        QGCLabel { text: qsTr("MGRS");    color: root._kc.deepSkyBlue; font.pointSize: ScreenTools.smallFontPointSize }
        QGCLabel {
            text: {
                var m = root._valid ? QGroundControl.corePlugin.kevaMgrs(root.coordinate) : ""
                return m === "" ? "--" : m
            }
            color:          root._kc.white
            font.pointSize: ScreenTools.smallFontPointSize
            width:          root._valueW
        }
        QGCLabel { text: qsTr("Terrain"); color: root._kc.deepSkyBlue; font.pointSize: ScreenTools.smallFontPointSize }
        QGCLabel {
            text:           (root._valid && !isNaN(root._terrain)) ? qsTr("%1 m AMSL").arg(root._terrain.toFixed(0)) : "--"
            color:          root._kc.white
            font.pointSize: ScreenTools.smallFontPointSize
            width:          root._valueW
        }
    }
}
