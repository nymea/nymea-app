if(CMAKE_CURRENT_SOURCE_DIR STREQUAL CMAKE_SOURCE_DIR)
    cmake_minimum_required(VERSION 3.16)
    project(nymea-app-tests LANGUAGES CXX)
    set(CMAKE_AUTOMOC ON)
    set(CMAKE_CXX_STANDARD 17)
    set(CMAKE_CXX_STANDARD_REQUIRED ON)
    enable_testing()
    get_filename_component(NYMEA_APP_SOURCE_ROOT "${CMAKE_CURRENT_SOURCE_DIR}/.." ABSOLUTE)
else()
    set(NYMEA_APP_SOURCE_ROOT "${CMAKE_SOURCE_DIR}")
endif()

find_package(Qt6 REQUIRED COMPONENTS Network Nfc Qml Test)

qt_add_executable(tst_nfchelper
    auto/tst_nfchelper.cpp
    ${NYMEA_APP_SOURCE_ROOT}/nymea-app/nfchelper.cpp
    ${NYMEA_APP_SOURCE_ROOT}/nymea-app/nfchelper.h
)

target_include_directories(tst_nfchelper PRIVATE
    ${NYMEA_APP_SOURCE_ROOT}/nymea-app
)

target_link_libraries(tst_nfchelper PRIVATE
    Qt6::Core
    Qt6::Nfc
    Qt6::Qml
    Qt6::Test
)

add_test(NAME tst_nfchelper COMMAND tst_nfchelper)

qt_add_executable(tst_platformpermissionsiossettings
    auto/platformintegration/tst_platformpermissionsiossettings.cpp
)

target_include_directories(tst_platformpermissionsiossettings PRIVATE
    ${NYMEA_APP_SOURCE_ROOT}/nymea-app
)

target_link_libraries(tst_platformpermissionsiossettings PRIVATE
    Qt6::Core
    Qt6::Test
)

add_test(NAME tst_platformpermissionsiossettings COMMAND tst_platformpermissionsiossettings)


qt_add_executable(tst_webinterfaceurls
    auto/tst_webinterfaceurls.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/serverconfiguration.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/serverconfiguration.h
)
target_include_directories(tst_webinterfaceurls PRIVATE ${NYMEA_APP_SOURCE_ROOT}/libnymea-app)
target_compile_definitions(tst_webinterfaceurls PRIVATE
    WEB_INTERFACE_URLS_SOURCE="${NYMEA_APP_SOURCE_ROOT}/nymea-app/ui/system/WebInterfaceUrls.js"
)
target_link_libraries(tst_webinterfaceurls PRIVATE Qt6::Core Qt6::Qml Qt6::Test)
add_test(NAME tst_webinterfaceurls COMMAND tst_webinterfaceurls)

qt_add_executable(tst_productinfo
    auto/tst_productinfo.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/connection/nymeahost.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/connection/nymeahost.h
)
target_include_directories(tst_productinfo PRIVATE ${NYMEA_APP_SOURCE_ROOT}/libnymea-app)
target_link_libraries(tst_productinfo PRIVATE Qt6::Core Qt6::Network Qt6::Test)
add_test(NAME tst_productinfo COMMAND tst_productinfo)

# NetworkInfo is compiled against stubbed Engine/JsonRpcClient headers to drive the protocol flow
qt_add_executable(tst_networkinfo
    auto/networkinfo/tst_networkinfo.cpp
    auto/networkinfo/stubs/engine.h
    auto/networkinfo/stubs/jsonrpc/jsonrpcclient.h
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinfo.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinfo.h
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinterfaces.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinterfaces.h
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinterfacesproxy.cpp
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/configuration/networkinterfacesproxy.h
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app/logging.cpp
)
target_include_directories(tst_networkinfo BEFORE PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/auto/networkinfo/stubs
    ${NYMEA_APP_SOURCE_ROOT}/libnymea-app
)
target_link_libraries(tst_networkinfo PRIVATE Qt6::Core Qt6::Test)
add_test(NAME tst_networkinfo COMMAND tst_networkinfo)

if(TARGET nymea-app-rfid)
    qt_add_executable(tst_rfidaccessconsumer auto/tst_rfidaccessconsumer.cpp)
    target_link_libraries(tst_rfidaccessconsumer PRIVATE nymea-app-rfid Qt6::Test)
    add_test(NAME tst_rfidaccessconsumer COMMAND tst_rfidaccessconsumer)
endif()
