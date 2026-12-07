TEMPLATE = lib
CONFIG += staticlib
TARGET = nymea-app-timekey
QT -= gui
QT += network websockets quick
include(../../shared.pri)
LIBS += -L$${top_builddir}/libnymea-app/ -lnymea-app
INCLUDEPATH += $${top_srcdir}/libnymea-app/
HEADERS += timekeymanager.h libnymea-app-timekey.h
SOURCES += timekeymanager.cpp
android: {
    LIBS += -L$${top_builddir}/libnymea-app/$${ANDROID_TARGET_ARCH}
    PRE_TARGETDEPS += $$top_builddir/libnymea-app/$${ANDROID_TARGET_ARCH}/libnymea-app_$${ANDROID_TARGET_ARCH}.a
    DESTDIR = $${ANDROID_TARGET_ARCH}
}
