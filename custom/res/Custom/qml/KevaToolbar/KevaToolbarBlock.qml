/****************************************************************************
 *
 * Daeyoung Ground Control - rounded block behind a toolbar indicator
 * (MR/FW, battery, GPS). Children are laid out in a row.
 *
 ****************************************************************************/

import QtQuick

import QGroundControl
import QGroundControl.ScreenTools

Rectangle {
    id: block

    default property alias content: contentRow.data
    property alias  spacing:    contentRow.spacing
    property real   hPad:       ScreenTools.defaultFontPixelWidth * 1.2

    readonly property var _kc:  QGroundControl.corePlugin.kevaColors

    // Same height and corners as the status box on the left of the toolbar. QGC's
    // indicator row is inset from the toolbar edges, so the size comes from the
    // toolbar height, not from the parent.
    anchors.verticalCenter: parent.verticalCenter
    width:          contentRow.width + hPad * 2
    height:         ScreenTools.toolbarHeight * 0.72
    radius:         ScreenTools.defaultFontPixelHeight / 6
    color:          "#1A1A1A"
    border.color:   _kc.border
    border.width:   1

    Row {
        id:                 contentRow
        anchors.centerIn:   parent
        height:             parent.height
    }
}
