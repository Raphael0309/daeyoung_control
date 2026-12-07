/****************************************************************************
 *
 * (c) 2009-2019 QGROUNDCONTROL PROJECT <http://www.qgroundcontrol.org>
 *
 * QGroundControl is licensed according to the terms in the file
 * COPYING.md in the root of the source code directory.
 *
 *   @brief Custom QGCCorePlugin Declaration
 *   @author Gus Grubba <gus@auterion.com>
 */

#pragma once

#include <QtCore/QTranslator>
#include <QtQml/QQmlAbstractUrlInterceptor>

#include "QGCCorePlugin.h"
#include "QGCOptions.h"

class CustomOptions;
class CustomPlugin;
class CustomSettings;
class QQmlApplicationEngine;

#ifdef KEVA_EDITION_MIL
namespace KevaSecurity { class AuthManager; class IdleLockController; }
#endif

#include <QtCore/QElapsedTimer>
#include <QtCore/QPointer>
#include <limits>
#include <QtCore/QVariantList>
#include <QtPositioning/QGeoCoordinate>
#include <QtCore/QVariantMap>
#include <atomic>

Q_DECLARE_LOGGING_CATEGORY(CustomLog)

class CustomFlyViewOptions : public QGCFlyViewOptions
{
public:
    CustomFlyViewOptions(CustomOptions* options, QObject* parent = nullptr);

    // Overrides from CustomFlyViewOptions
    bool                    showInstrumentPanel         (void) const final;
    bool                    showMultiVehicleList        (void) const final;
};

/*===========================================================================*/

class CustomOptions : public QGCOptions
{
public:
    CustomOptions(CustomPlugin *plugin, QObject* parent = nullptr);

    // Overrides from QGCOptions
    bool                    wifiReliableForCalibration  (void) const final;
    bool                    showFirmwareUpgrade         (void) const final;
    QGCFlyViewOptions*      flyViewOptions(void) const final;

private:
    QGCCorePlugin *_plugin = nullptr;
    CustomFlyViewOptions *_flyViewOptions = nullptr;
};

/*===========================================================================*/

class CustomPlugin : public QGCCorePlugin
{
    Q_OBJECT

    // Session and role information for QML (fixed for the life of the application;
    // switching user means restarting). In the COM edition everything is allowed.
    Q_PROPERTY(bool     kevaSecured             READ kevaSecured                CONSTANT)
    Q_PROPERTY(bool     kevaIsAdmin             READ kevaIsAdmin                CONSTANT)
    Q_PROPERTY(QString  kevaUserId              READ kevaUserId                 CONSTANT)
    Q_PROPERTY(bool     kevaCanControlVehicle   READ kevaCanControlVehicle      CONSTANT)
    Q_PROPERTY(bool     kevaCanPlan             READ kevaCanPlan                CONSTANT)
    Q_PROPERTY(bool     kevaCanConfigureVehicle READ kevaCanConfigureVehicle    CONSTANT)
    // Brand colours for QML parts the QGC palette has no slot for (see KevaTheme.h)
    Q_PROPERTY(QVariantMap kevaColors           READ kevaColors                 CONSTANT)
    // Desktop window runs full screen (no title bar); Minimize / Exit Application are in the logo menu
    Q_PROPERTY(bool kevaFullScreen              READ kevaFullScreen             CONSTANT)
    // Status Data panel Thr%: [FW, M1, M2, M3, M4] output in percent (NaN = unknown),
    // from SERVO_OUTPUT_RAW of the active vehicle scaled with its actuator parameters.
    // Empty when no data for 3 s.
    Q_PROPERTY(QVariantList kevaMotorOutputs    READ kevaMotorOutputs           NOTIFY kevaMotorOutputsChanged)
    // Status Data panel target dials: altMin / altMax / altStep (m), airspeedStep / airspeedMax (m/s)
    Q_PROPERTY(QVariantMap kevaSetpointLimits   READ kevaSetpointLimits         CONSTANT)
    // Plan view cursor readout: terrain height (m AMSL) at the last coordinate passed to
    // kevaRequestTerrain(), NaN while unknown / loading / unavailable (offline)
    Q_PROPERTY(double kevaCursorTerrain         READ kevaCursorTerrain          NOTIFY kevaCursorTerrainChanged)

public:
    explicit CustomPlugin(QObject *parent = nullptr);
    ~CustomPlugin();

    static QGCCorePlugin *instance();

    // Overrides from QGCCorePlugin
    void init() final;
    void cleanup() final;
    QGCOptions*             options                         (void) final;
    QString                 brandImageIndoor                (void) const final;
    QString                 brandImageOutdoor               (void) const final;
    bool                    overrideSettingsGroupVisibility (const QString &name) final;
    bool                    adjustSettingMetaData           (const QString& settingsGroup, FactMetaData& metaData) final;
    void                    paletteOverride                 (const QString &colorName, QGCPalette::PaletteColorInfo_t& colorInfo) final;
    QQmlApplicationEngine*  createQmlApplicationEngine      (QObject* parent) final;
    QList<int>              firstRunPromptStdIds            () final;
    bool                    vehicleControlAllowed           (int command) final;
    bool                    mavlinkMessage                  (Vehicle *vehicle, LinkInterface *link, const mavlink_message_t &message) final;

    bool    kevaSecured             () const;
    bool    kevaIsAdmin             () const;
    QString kevaUserId              () const;
    bool    kevaCanControlVehicle   () const;
    bool    kevaCanPlan             () const;
    bool    kevaCanConfigureVehicle () const;
    QVariantMap kevaColors          () const;
    Q_INVOKABLE bool kevaSettingsPageAllowed(const QString &pageUrl) const;
    QVariantList kevaMotorOutputs   () const { return _motorOutputs; }
    bool kevaFullScreen             () const { return true; }
    /// MGRS with 1 m precision, e.g. "52S CG 16486 58021"; empty for an invalid coordinate.
    Q_INVOKABLE QString kevaMgrs(const QGeoCoordinate &coord) const;
    QVariantMap kevaSetpointLimits  () const;
    /// New target altitude (relative to home, m) for the active vehicle: it stops a running
    /// mission / takeoff and holds at the new altitude. Rounded to the step and limited to the range.
    /// Returns false when not sent (no vehicle, not flying, no permission, altitude unknown).
    Q_INVOKABLE bool kevaSetTargetAltitude(double altitudeRel);
    /// New target airspeed (m/s) in fixed-wing flight, limited to FW_AIRSPD_MIN..FW_AIRSPD_MAX (at most 100 m/s).
    Q_INVOKABLE bool kevaSetTargetAirspeed(double airspeed);
    double kevaCursorTerrain        () const { return _cursorTerrain; }
    /// Terrain height under the Plan view cursor; debounced, cache first, then QGC's terrain service.
    Q_INVOKABLE void kevaRequestTerrain(const QGeoCoordinate &coord);

signals:
    void kevaMotorOutputsChanged();
    void kevaCursorTerrainChanged();

public:
#ifdef KEVA_EDITION_MIL
    /// Login session of the secured edition (role, user ID). Valid after init().
    KevaSecurity::AuthManager *authManager() const { return _auth; }
#endif

private slots:
    void _advancedChanged(bool advanced);

private:
    void _addSettingsEntry(const QString& title, const char* qmlFile, const char* iconFile = nullptr);
    void _checkMotorOutputs();
    QVariantList _motorPercents(Vehicle *vehicle) const;

private:
    CustomOptions*  _options = nullptr;
    QQmlApplicationEngine *_qmlEngine = nullptr;
    class CustomOverrideInterceptor *_selector = nullptr;
    QVariantList    _customSettingsList; // Not to be mixed up with QGCCorePlugin implementation
    QVariantList    _motorOutputs;
    QElapsedTimer   _motorOutputsAge;
    QPointer<Vehicle> _motorOutputsVehicle;
    uint16_t        _servoPortValues[2][16] = {};     // last SERVO_OUTPUT_RAW per port (0 / 1)
    QElapsedTimer   _servoPortAge[2];
    double          _cursorTerrain = std::numeric_limits<double>::quiet_NaN();
    QGeoCoordinate  _cursorTerrainCoord;
    quint64         _cursorTerrainSeq = 0;
    class QTimer   *_cursorTerrainTimer = nullptr;
    void _setCursorTerrain(double value);
    void _queryCursorTerrain();
#ifdef KEVA_EDITION_MIL
    KevaSecurity::AuthManager *_auth = nullptr;
    KevaSecurity::IdleLockController *_idleLock = nullptr;
    std::atomic<bool> _vehicleControlRestricted { false };
    QElapsedTimer _lastDeniedNotice;
#endif
};

/*===========================================================================*/

class CustomOverrideInterceptor : public QQmlAbstractUrlInterceptor
{
public:
    CustomOverrideInterceptor();

    QUrl intercept(const QUrl &url, QQmlAbstractUrlInterceptor::DataType type) final;
};
