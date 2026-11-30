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
    property real   hPad:       ScreenTools.defaultFontPixelWidth

    readonly property var _kc:  QGroundControl.corePlugin.kevaColors

    anchors.verticalCenter: parent.verticalCenter
    width:          contentRow.width + hPad * 2
    height:         parent ? parent.height * 0.8 : 0
    radius:         height * 0.2
    color:          "#1A1A1A"
    border.color:   _kc.border
    border.width:   1

    Row {
        id:                 contentRow
        anchors.centerIn:   parent
        height:             parent.height
    }
}
