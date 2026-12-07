add_library(nymea-app-timekey STATIC timekeymanager.cpp timekeymanager.h libnymea-app-timekey.h)
target_include_directories(nymea-app-timekey PUBLIC ${CMAKE_CURRENT_SOURCE_DIR} ${CMAKE_SOURCE_DIR}/libnymea-app ${CMAKE_BINARY_DIR})
target_link_libraries(nymea-app-timekey PUBLIC nymea-app-core Qt6::Core Qt6::Network Qt6::WebSockets Qt6::Quick Qt6::Qml)
