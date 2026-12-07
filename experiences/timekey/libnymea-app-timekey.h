// SPDX-License-Identifier: GPL-3.0-or-later
#ifndef LIBNYMEA_APP_TIMEKEY_H
#define LIBNYMEA_APP_TIMEKEY_H

#include <QtQml>
#include "timekeymanager.h"

namespace Nymea { namespace Timekey {
inline void registerQmlTypes()
{
    qmlRegisterType<TimekeyManager>("Nymea.Timekey", 1, 0, "TimekeyManager");
}
}}

#endif
