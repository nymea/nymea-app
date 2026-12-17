TEMPLATE=app
include(../shared.pri)

TARGET=$${APPLICATION_NAME}

QT += network qml quick quickcontrols2 svg websockets bluetooth charts gui-private nfc

qtHaveModule(webview) {
    QT += webview
    DEFINES += HAVE_WEBVIEW
}

INCLUDEPATH += $$top_srcdir/libnymea-app \
               $$top_srcdir/experiences/airconditioning \
               $$top_srcdir/experiences/evdash \
               $$top_srcdir/experiences/rfid \
               $$top_srcdir/experiences/ngw \
               $$top_srcdir/experiences/timekey

linux:!android:LIBS += -L$$top_builddir/libnymea-app/ -lnymea-app \
                       -L$$top_builddir/experiences/airconditioning -lnymea-app-airconditioning \
                       -L$$top_builddir/experiences/evdash -lnymea-app-evdash \
                       -L$$top_builddir/experiences/rfid -lnymea-app-rfid \
                       -L$$top_builddir/experiences/ngw -lnymea-app-ngw \
                       -L$$top_builddir/experiences/timekey -lnymea-app-timekey

macx:LIBS += -L$$top_builddir/libnymea-app/ -lnymea-app \
             -L$$top_builddir/experiences/airconditioning -lnymea-app-airconditioning \
             -L$$top_builddir/experiences/evdash -lnymea-app-evdash \
             -L$$top_builddir/experiences/rfid -lnymea-app-rfid \
             -L$$top_builddir/experiences/ngw -lnymea-app-ngw \
             -L$$top_builddir/experiences/timekey -lnymea-app-timekey


win32:Debug:LIBS += -L$$top_builddir/libnymea-app/debug -lnymea-app \
                    -L$$top_builddir/experiences/airconditioning/debug -lnymea-app-airconditioning \
                    -L$$top_builddir/experiences/evdash/debug -lnymea-app-evdash \
                    -L$$top_builddir/experiences/rfid/debug -lnymea-app-rfid \
                    -L$$top_builddir/experiences/ngw/debug -lnymea-app-ngw \
                    -L$$top_builddir/experiences/timekey/debug -lnymea-app-timekey

win32:Release:LIBS += -L$$top_builddir/libnymea-app/release -lnymea-app \
                      -L$$top_builddir/experiences/airconditioning/release -lnymea-app-airconditioning \
                      -L$$top_builddir/experiences/evdash/release -lnymea-app-evdash \
                      -L$$top_builddir/experiences/rfid/release -lnymea-app-rfid \
                      -L$$top_builddir/experiences/ngw/release -lnymea-app-ngw \
                      -L$$top_builddir/experiences/timekey/release -lnymea-app-timekey

win32:CXX_FLAGS += /w

linux:!android:!nozeroconf:LIBS += -lavahi-client -lavahi-common

linux:!android:PRE_TARGETDEPS += $$top_builddir/libnymea-app/libnymea-app.a \
                                 $$top_builddir/experiences/airconditioning/libnymea-app-airconditioning.a \
                                 $$top_builddir/experiences/evdash/libnymea-app-evdash.a \
                                 $$top_builddir/experiences/rfid/libnymea-app-rfid.a \
                                 $$top_builddir/experiences/ngw/libnymea-app-ngw.a \
                                 $$top_builddir/experiences/timekey/libnymea-app-timekey.a

macx:PRE_TARGETDEPS += $$top_builddir/libnymea-app/libnymea-app.a \
                       $$top_builddir/experiences/airconditioning/libnymea-app-airconditioning.a \
                       $$top_builddir/experiences/evdash/libnymea-app-evdash.a \
                       $$top_builddir/experiences/rfid/libnymea-app-rfid.a \
                       $$top_builddir/experiences/ngw/libnymea-app-ngw.a \
                       $$top_builddir/experiences/timekey/libnymea-app-timekey.a

HEADERS += \
    configuredhostsmodel.h \
    dashboard/dashboarditem.h \
    dashboard/dashboardmodel.h \
    mouseobserver.h \
    nfchelper.h \
    nfcthingactionwriter.h \
    platformintegration/generic/screenhelper.h \
    platformintegration/platformpermissions.h \
    stylecontroller.h \
    pushnotifications.h \
    platformhelper.h \
    ruletemplates/messages.h \
    utils/privacypolicyhelper.h \
    utils/qhashqml.h

SOURCES += main.cpp \
    configuredhostsmodel.cpp \
    dashboard/dashboarditem.cpp \
    dashboard/dashboardmodel.cpp \
    mouseobserver.cpp \
    nfchelper.cpp \
    nfcthingactionwriter.cpp \
    platformintegration/platformpermissions.cpp \
    stylecontroller.cpp \
    pushnotifications.cpp \
    platformhelper.cpp \
    platformintegration/generic/screenhelper.cpp \
    utils/privacypolicyhelper.cpp \
    utils/qhashqml.cpp

RESOURCES += resources.qrc \
    ruletemplates.qrc \
    images.qrc \
    translations.qrc \

linux:!android:!ubports: {
    HEADERS += platformintegration/generic/platformhelpergeneric.h
    SOURCES += platformintegration/generic/platformhelpergeneric.cpp
}

!equals(OVERLAY_PATH, "") {
    include($${OVERLAY_PATH}/overlay.pri)
    DEFINES += OVERLAY_PATH=\\\"$${OVERLAY_PATH}\\\"
} else {
    RESOURCES += styles.qrc
}

# Load icon set depending on the configuration
material-icons {
    message(Using material icon set)
    RESOURCES += ui/icons/material/icons.qrc
} else {
    message(Using suru icon set)
    RESOURCES += ui/icons/suru/icons.qrc
}

android {
    include(../3rdParty/android/android_openssl/openssl.pri)

    ANDROID_MIN_SDK_VERSION = 21
    ANDROID_TARGET_SDK_VERSION = 36

    HEADERS += platformintegration/android/platformhelperandroid.h \
               platformintegration/android/platformpermissionsandroid.h \

    SOURCES += platformintegration/android/platformhelperandroid.cpp \
               platformintegration/android/platformpermissionsandroid.cpp \

    CORE_LIBS += -L$${top_builddir}/libnymea-app/$${ANDROID_TARGET_ARCH}
    AIRCONDITIONING_LIBS += -L$${top_builddir}/experiences/airconditioning/$${ANDROID_TARGET_ARCH}
    EVDASH_LIBS += -L$${top_builddir}/experiences/evdash/$${ANDROID_TARGET_ARCH}
    RFID_LIBS += -L$${top_builddir}/experiences/rfid/$${ANDROID_TARGET_ARCH}
    NGW_LIBS += -L$${top_builddir}/experiences/ngw/$${ANDROID_TARGET_ARCH}
    TIMEKEY_LIBS += -L$${top_builddir}/experiences/timekey/$${ANDROID_TARGET_ARCH}

    LIBS += $${CORE_LIBS} -lnymea-app_$${ANDROID_TARGET_ARCH} \
            $${AIRCONDITIONING_LIBS} -lnymea-app-airconditioning_$${ANDROID_TARGET_ARCH} \
            $${EVDASH_LIBS} -lnymea-app-evdash_$${ANDROID_TARGET_ARCH} \
            $${RFID_LIBS} -lnymea-app-rfid_$${ANDROID_TARGET_ARCH} \
            $${NGW_LIBS} -lnymea-app-ngw_$${ANDROID_TARGET_ARCH} \
            $${TIMEKEY_LIBS} -lnymea-app-timekey_$${ANDROID_TARGET_ARCH}

    versioninfo.files = ../version.txt
    versioninfo.path = /
    INSTALLS += versioninfo

    DISTFILES += \
        $$ANDROID_PACKAGE_SOURCE_DIR/AndroidManifest.xml \
        $$ANDROID_PACKAGE_SOURCE_DIR/google-services.json \
        $$ANDROID_PACKAGE_SOURCE_DIR/gradlew \
        $$ANDROID_PACKAGE_SOURCE_DIR/res/values/libs.xml \
        $$ANDROID_PACKAGE_SOURCE_DIR/res/values/styles.xml \
        $$ANDROID_PACKAGE_SOURCE_DIR/build.gradle \
        $$ANDROID_PACKAGE_SOURCE_DIR/gradle/wrapper/gradle-wrapper.properties \
        $$ANDROID_PACKAGE_SOURCE_DIR/gradlew.bat \
        $$ANDROID_PACKAGE_SOURCE_DIR/gradle.properties \
        $$ANDROID_PACKAGE_SOURCE_DIR/LICENSE \
        platformintegration/android/java/io/guh/nymeaapp/NymeaAppActivity.java \
        platformintegration/android/java-firebase/io/guh/nymeaapp/NymeaAppNotificationService.java \

    !no-firebase: {
        INCLUDEPATH += $${top_srcdir}/3rdParty/android/firebase_cpp_sdk/include
        LIBS += -L$${top_srcdir}/3rdParty/android/firebase_cpp_sdk/libs/android/$$ANDROID_TARGET_ARCH/c++/ -lfirebase_messaging -lfirebase_app
    }
}

macx: {
    HEADERS += platformintegration/generic/platformhelpergeneric.h
    SOURCES += platformintegration/generic/platformhelpergeneric.cpp

    PRODUCT_NAME=$$TARGET

    QMAKE_TARGET_BUNDLE_PREFIX = io.nymea
    QMAKE_BUNDLE = nymeaApp.mac

    plist.input = $${MACX_PACKAGE_DIR}/Info.plist.in
    plist.output = $$OUT_PWD/Info.plist
    QMAKE_SUBSTITUTES += plist
    QMAKE_INFO_PLIST = $$OUT_PWD/Info.plist
    OTHER_FILES += $${MACX_PACKAGE_DIR}/Info.plist.in \
                   $${MACX_PACKAGE_DIR}/$${APPLICATION_NAME}.entitlements

    ICON = $${MACX_PACKAGE_DIR}/AppIcon.icns

    OSX_ENTITLEMENTS.name = CODE_SIGN_ENTITLEMENTS
    OSX_ENTITLEMENTS.value = $$files($${MACX_PACKAGE_DIR}/$${APPLICATION_NAME}.entitlements)
    QMAKE_MAC_XCODE_SETTINGS += OSX_ENTITLEMENTS
}

ios: {
    message("iOS build")
    HEADERS += platformintegration/ios/platformhelperios.h \
               platformintegration/ios/platformpermissionsios.h \

    SOURCES += platformintegration/ios/platformhelperios.cpp \
               platformintegration/ios/platformpermissionsios.cpp \

    OBJECTIVE_SOURCES += platformintegration/ios/platformhelperios.mm \
                         platformintegration/ios/pushnotifications.mm \
                         platformintegration/ios/platformpermissionsios.mm \

    OTHER_FILES += $${OBJECTIVE_SOURCES}

    LIBS += -framework CoreLocation \
            -framework CoreBluetooth \
            -framework CoreNFC \
            -framework Network

    # Add Firebase SDK
    QMAKE_LFLAGS += -ObjC $(inherited)
    DEFINES += FIREBASE_ANALYTICS_SUPPRESS_WARNING
    firebase_files.files += $$files($${IOS_PACKAGE_DIR}/GoogleService-Info.plist)
    QMAKE_BUNDLE_DATA += firebase_files
    INCLUDEPATH += ../3rdParty/ios/

    LIBS += -F$$PWD/../3rdParty/ios/Firebase/FirebaseAnalytics/ \
            -F$$PWD/../3rdParty/ios/Firebase/FirebaseMessaging

    LIBS += -framework "FirebaseMessaging" \
            -framework "GoogleUtilities" \
            -framework "Protobuf" \
            -framework "FirebaseCore" \
            -framework "FirebaseInstanceID" \
            -framework "FirebaseInstallations" \
            -framework "PromisesObjC" \

    LIBS += -L$$top_builddir/libnymea-app -lnymea-app \
            -L$$top_builddir/experiences/airconditioning -lnymea-app-airconditioning \
            -L$$top_builddir/experiences/evdash -lnymea-app-evdash \
            -L$$top_builddir/experiences/rfid -lnymea-app-rfid \
            -L$$top_builddir/experiences/ngw -lnymea-app-ngw \
            -L$$top_builddir/experiences/timekey -lnymea-app-timekey

    PRE_TARGETDEPS += $$top_builddir/libnymea-app/libnymea-app.a \
        $$top_builddir/experiences/airconditioning/libnymea-app-airconditioning.a \
        $$top_builddir/experiences/evdash/libnymea-app-evdash.a \
        $$top_builddir/experiences/rfid/libnymea-app-rfid.a \
        $$top_builddir/experiences/ngw/libnymea-app-ngw.a \
        $$top_builddir/experiences/timekey/libnymea-app-timekey.a

    # Configure generated xcode project to have our bundle id
    QMAKE_TARGET_BUNDLE_PREFIX=$${IOS_BUNDLE_PREFIX}
    QMAKE_BUNDLE=$${IOS_BUNDLE_NAME}
    plist.input = $${IOS_PACKAGE_DIR}/Info.plist.in
    plist.output = $$OUT_PWD/Info.plist
    QMAKE_SUBSTITUTES += plist
    QMAKE_INFO_PLIST = $$OUT_PWD/Info.plist
    OTHER_FILES += $${IOS_PACKAGE_DIR}/Info.plist.in \
                   $${IOS_PACKAGE_DIR}/app.entitlements \
                   $${IOS_PACKAGE_DIR}/GoogleService-Info.plist

    QMAKE_ASSET_CATALOGS += $${IOS_PACKAGE_DIR}/Assets.xcassets

    ios_launch_images.files += $${IOS_PACKAGE_DIR}/NymeaLaunchScreen.storyboard
    QMAKE_BUNDLE_DATA += ios_launch_images

    DEFINES += QT_STATICPLUGIN
    QTPLUGIN += qdarwinbluetoothpermission

    IOS_DEVELOPMENT_TEAM.name = DEVELOPMENT_TEAM
    IOS_DEVELOPMENT_TEAM.value = $$IOS_TEAM_ID
    QMAKE_MAC_XCODE_SETTINGS += IOS_DEVELOPMENT_TEAM

    IOS_ENTITLEMENTS.name = CODE_SIGN_ENTITLEMENTS
    IOS_ENTITLEMENTS.value = $$files($${IOS_PACKAGE_DIR}/app.entitlements)
    QMAKE_MAC_XCODE_SETTINGS += IOS_ENTITLEMENTS
}

ubports: {
    DEFINES += UBPORTS

    CONFIG += link_pkgconfig
    greaterThan(QT_MAJOR_VERSION, 5) {
        PKGCONFIG += lomiri-connectivity-qt6
    } else {
        PKGCONFIG += lomiri-connectivity-qt1
    }

    HEADERS += platformintegration/ubports/pushclient.h \
               platformintegration/ubports/platformhelperubports.h \

    SOURCES += platformintegration/ubports/pushclient.cpp \
               platformintegration/ubports/platformhelperubports.cpp \
}

win32 {
    HEADERS += platformintegration/generic/platformhelpergeneric.h
    SOURCES += platformintegration/generic/platformhelpergeneric.cpp

    RC_ICONS += $${WIN_PACKAGE_DIR_SLASH}/packages/$${PACKAGE_URN}/meta/logo.ico

    VERSION = $${APP_VERSION}
    QMAKE_TARGET_COMPANY = $${ORGANISATION_NAME}
    QMAKE_TARGET_PRODUCT = $${APPLICATION_NAME}
    QMAKE_TARGET_DESCRIPTION = "$${APPLICATION_NAME}"
    QMAKE_TARGET_COPYRIGHT = "Copyright (C) $${ORGANISATION_NAME}"

    installerIss.input = $${WIN_PACKAGE_DIR_SLASH}/packages/$${PACKAGE_URN}/meta/installer.iss.in
    installerIss.output = $$OUT_PWD/installer.iss
    QMAKE_SUBSTITUTES += installerIss
}

target.path = /usr/bin
INSTALLS += target

DISTFILES +=
