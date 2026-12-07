/****************************************************************************
 *
 * (c) 2009-2020 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 ****************************************************************************/

import QtQuick
import QtQuick.Window
import QtQuick.Controls
import QtCore

import QGroundControl
import QGroundControl.ScreenTools

Item {
    property Window window

    property bool _enabled: !ScreenTools.isMobile && !ScreenTools.fakeMobile && QGroundControl.corePlugin.options.enableSaveMainWindowPosition

    Settings {
        id:         s
        category:   "MainWindowState"

        property int x
        property int y
        property int width
        property int height
        property int visibility
        property string kevaScreenName      // KEVA custom build: monitor used last time (full screen)
    }

    function _setDefaultDesktopWindowSize() {
        window.width = Math.min(250 * Screen.pixelDensity, Screen.width);
        window.height = Math.min(150 * Screen.pixelDensity, Screen.height);
    }

    Component.onCompleted: {
        if (ScreenTools.fakeMobile) {
            window.width = ScreenTools.screenWidth
            window.height = ScreenTools.screenHeight
        } else if (ScreenTools.isMobile) {
            window.showFullScreen();
        } else if (QGroundControl.corePlugin.kevaFullScreen) {
            // KEVA custom build: no title bar - full screen on the monitor used last time
            for (var i = 0; i < Qt.application.screens.length; i++) {
                if (Qt.application.screens[i].name === s.kevaScreenName) {
                    window.screen = Qt.application.screens[i]
                    break
                }
            }
            window.showFullScreen();
        } else if (QGroundControl.corePlugin.options.enableSaveMainWindowPosition) {
            window.minimumWidth = Math.min(ScreenTools.defaultFontPixelWidth * 100, Screen.width)
            window.minimumHeight = Math.min(ScreenTools.defaultFontPixelWidth * 50, Screen.height)
            if (s.width && s.height) {
                window.x = s.x;
                window.y = s.y;
                window.width = s.width;
                window.height = s.height;
                window.visibility = s.visibility;
            } else {
                _setDefaultDesktopWindowSize()
            }
        } else {
            _setDefaultDesktopWindowSize()
        }
    }

    Connections {
        target:                         window
        function onXChanged()           { if(_enabled) saveSettingsTimer.restart() }
        function onYChanged()           { if(_enabled) saveSettingsTimer.restart() }
        function onWidthChanged()       { if(_enabled) saveSettingsTimer.restart() }
        function onHeightChanged()      { if(_enabled) saveSettingsTimer.restart() }
        function onVisibilityChanged()  {
            if(_enabled) saveSettingsTimer.restart()
            // KEVA custom build: back to full screen after a restore from the taskbar (or Win+Down)
            if (_kevaFullScreen) {
                if (window.visibility === ApplicationWindow.Minimized) {
                    _kevaWasMinimized = true
                    _kevaRestoreAttempts = 0
                } else if (window.visibility !== ApplicationWindow.Hidden) {
                    if (_kevaWasMinimized || window.visibility !== ApplicationWindow.FullScreen) {
                        _kevaWasMinimized = false
                        _kevaRestoreTimer.restart()
                    }
                }
            }
        }
        // KEVA custom build: Windows can bring a minimized full-screen window back at its (never used,
        // small) normal size while Qt still reports FullScreen; check the size when it becomes active
        function onActiveChanged() {
            if (_kevaFullScreen && window.active && window.visibility !== ApplicationWindow.Minimized && _kevaTooSmall()) {
                _kevaRestoreAttempts = 0
                _kevaRestoreTimer.restart()
            }
        }
    }

    // KEVA custom build: full screen restore
    readonly property bool _kevaFullScreen: QGroundControl.corePlugin.kevaFullScreen === true && !ScreenTools.isMobile && !ScreenTools.fakeMobile
    property bool _kevaWasMinimized: false
    property int  _kevaRestoreAttempts: 0     // at most 2 per restore, so an odd screen size cannot loop

    function _kevaTooSmall() {
        return window.screen && (window.width < window.screen.width - 1 || window.height < window.screen.height - 1)
    }

    // Short delay so Windows has finished its own restore; leaving full screen first makes Qt
    // apply full screen again even when it believes the window is already full screen
    Timer {
        id:             _kevaRestoreTimer
        interval:       150
        repeat:         false
        onTriggered: {
            if (window.visibility === ApplicationWindow.Minimized) {
                return
            }
            if (window.visibility === ApplicationWindow.FullScreen && !_kevaTooSmall()) {
                return
            }
            if (_kevaRestoreAttempts >= 2) {
                return
            }
            _kevaRestoreAttempts++
            window.showNormal()
            window.showFullScreen()
        }
    }

    Timer {
        id:             saveSettingsTimer
        interval:       500
        repeat:         false
        onTriggered:    saveSettings()
    }

    function saveSettings() {
        if (_enabled) {
            switch(window.visibility) {
            case ApplicationWindow.Windowed:
                s.x = window.x;
                s.y = window.y;
                s.width = window.width;
                s.height = window.height;
                s.visibility = window.visibility;
                break;
            case ApplicationWindow.FullScreen:
                s.visibility = window.visibility;
                if (window.screen) {
                    s.kevaScreenName = window.screen.name;     // KEVA custom build
                }
                break;
            case ApplicationWindow.Maximized:
                s.visibility = window.visibility;
                break;
            }
        }
    }
}
