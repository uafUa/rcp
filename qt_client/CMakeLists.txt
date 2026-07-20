cmake_minimum_required(VERSION 3.21)

project(RecipeRoomQtClient VERSION 0.1.0 LANGUAGES CXX)

include(CTest)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)

find_package(Qt6 6.11 REQUIRED COMPONENTS
    Concurrent
    Core
    Gui
    Grpc
    Network
    Protobuf
    Qml
    Quick
    QuickControls2
)

# QZipReader is intentionally isolated in import_bundle_loader.cpp. Qt does not
# yet expose a public ZIP reader, so the client pins this private API to Qt 6.11.
find_package(Qt6 6.11 REQUIRED COMPONENTS CorePrivate)

qt_standard_project_setup(REQUIRES 6.11)

set(RECIPE_PROTO "${CMAKE_CURRENT_SOURCE_DIR}/../shared/proto/recipe.proto")

qt_add_protobuf(recipe_qt_proto
    PROTO_FILES "${RECIPE_PROTO}"
)

qt_add_grpc(recipe_qt_proto CLIENT
    PROTO_FILES "${RECIPE_PROTO}"
)

# Qt generates one registration unit for the full service schema. MinGW needs
# the PE/COFF big-object mode for this project's unusually large message set.
if(MINGW)
    target_compile_options(recipe_qt_proto_qtprotoreg PRIVATE -Wa,-mbig-obj)
endif()

qt_add_executable(recipe-qt-client
    src/import_controller.cpp
    src/import_controller.h
    src/import_grpc_executor.cpp
    src/import_grpc_executor.h
    src/import_bundle_loader.cpp
    src/import_bundle_loader.h
    src/import_preview.cpp
    src/import_preview.h
    src/import_types.cpp
    src/import_types.h
    src/app_controller.cpp
    src/app_controller.h
    src/main.cpp
    src/qt_grpc_recipe_gateway.cpp
    src/qt_grpc_recipe_gateway.h
    src/recipe_gateway.h
    src/recipe_detail_model.cpp
    src/recipe_detail_model.h
    src/recipe_list_model.cpp
    src/recipe_list_model.h
    src/recipe_types.h
    src/reference_library_controller.cpp
    src/reference_library_controller.h
    src/shopping_list_controller.cpp
    src/shopping_list_controller.h
    src/taxonomy_controller.cpp
    src/taxonomy_controller.h
)

set_source_files_properties(qml/Theme.qml PROPERTIES
    QT_QML_SINGLETON_TYPE TRUE
)

qt_add_qml_module(recipe-qt-client
    URI RecipeRoom
    VERSION 1.0
    QML_FILES
        qml/Theme.qml
        qml/Main.qml
        qml/components/ConnectionDialog.qml
        qml/components/RecipeCard.qml
        qml/components/StatusPill.qml
        qml/screens/RecipeDetailPage.qml
        qml/screens/ImportPage.qml
        qml/screens/ReferenceLibrariesPage.qml
        qml/screens/ShoppingListPage.qml
        qml/screens/TaxonomyPage.qml
)

target_link_libraries(recipe-qt-client PRIVATE
    Qt6::Concurrent
    Qt6::Core
    Qt6::CorePrivate
    Qt6::Gui
    Qt6::Grpc
    Qt6::Network
    Qt6::Protobuf
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
    recipe_qt_proto
)

target_include_directories(recipe-qt-client PRIVATE
    "${CMAKE_CURRENT_SOURCE_DIR}/src"
)

set_target_properties(recipe-qt-client PROPERTIES
    WIN32_EXECUTABLE TRUE
    MACOSX_BUNDLE TRUE
    MACOSX_BUNDLE_BUNDLE_NAME "Recipe Room"
    MACOSX_BUNDLE_GUI_IDENTIFIER "org.reciperoom.client"
)

if(IOS)
    # iOS requires a purpose string before opening connections to a home-core
    # server on the local network. Keep the rest of the bundle metadata aligned
    # with Qt's generated defaults in the checked-in template.
    set_target_properties(recipe-qt-client PROPERTIES
        MACOSX_BUNDLE_INFO_PLIST
            "${CMAKE_CURRENT_SOURCE_DIR}/platform/ios/Info.plist.in"
    )
endif()

if(ANDROID)
    set_target_properties(recipe-qt-client PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/platform/android"
        QT_ANDROID_PACKAGE_NAME "org.reciperoom.client.poc"
        QT_ANDROID_VERSION_NAME "0.1.0"
        QT_ANDROID_VERSION_CODE 1
    )
endif()

install(TARGETS recipe-qt-client
    BUNDLE DESTINATION .
    LIBRARY DESTINATION lib
    RUNTIME DESTINATION bin
)

if(BUILD_TESTING AND NOT ANDROID)
    find_package(Qt6 6.11 REQUIRED COMPONENTS Test)
    qt_add_executable(recipe-detail-model-test
        tests/recipe_detail_model_test.cpp
        src/recipe_detail_model.cpp
        src/recipe_detail_model.h
        src/recipe_types.h
    )
    target_include_directories(recipe-detail-model-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_link_libraries(recipe-detail-model-test PRIVATE
        Qt6::Core
        Qt6::Gui
        Qt6::Qml
        Qt6::Test
    )
    add_test(NAME recipe-detail-model-test COMMAND recipe-detail-model-test)
    set_tests_properties(recipe-detail-model-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 20
    )

    qt_add_executable(reference-library-controller-test
        tests/reference_library_controller_test.cpp
        src/reference_library_controller.cpp
        src/reference_library_controller.h
        src/recipe_types.h
    )
    target_include_directories(reference-library-controller-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_link_libraries(reference-library-controller-test PRIVATE
        Qt6::Core
        Qt6::Qml
        Qt6::Test
    )
    add_test(NAME reference-library-controller-test
             COMMAND reference-library-controller-test)
    set_tests_properties(reference-library-controller-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 20
    )

    qt_add_executable(shopping-list-controller-test
        tests/shopping_list_controller_test.cpp
        src/shopping_list_controller.cpp
        src/shopping_list_controller.h
        src/recipe_types.h
    )
    target_include_directories(shopping-list-controller-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_link_libraries(shopping-list-controller-test PRIVATE
        Qt6::Core
        Qt6::Qml
        Qt6::Test
    )
    add_test(NAME shopping-list-controller-test
             COMMAND shopping-list-controller-test)
    set_tests_properties(shopping-list-controller-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 20
    )

    qt_add_executable(taxonomy-controller-test
        tests/taxonomy_controller_test.cpp
        src/taxonomy_controller.cpp
        src/taxonomy_controller.h
        src/recipe_types.h
    )
    target_include_directories(taxonomy-controller-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_link_libraries(taxonomy-controller-test PRIVATE
        Qt6::Core
        Qt6::Qml
        Qt6::Test
    )
    add_test(NAME taxonomy-controller-test COMMAND taxonomy-controller-test)
    set_tests_properties(taxonomy-controller-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 20
    )

    qt_add_executable(import-bundle-loader-test
        tests/import_bundle_loader_test.cpp
        src/import_bundle_loader.cpp
        src/import_bundle_loader.h
        src/import_types.cpp
        src/import_types.h
    )
    target_include_directories(import-bundle-loader-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_compile_definitions(import-bundle-loader-test PRIVATE
        RECIPE_SOURCE_ROOT="${CMAKE_CURRENT_SOURCE_DIR}/.."
    )
    target_link_libraries(import-bundle-loader-test PRIVATE
        Qt6::Core
        Qt6::CorePrivate
        Qt6::Test
    )
    add_test(NAME import-bundle-loader-test COMMAND import-bundle-loader-test)
    set_tests_properties(import-bundle-loader-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 30
    )

    qt_add_executable(import-preview-test
        tests/import_preview_test.cpp
        src/import_bundle_loader.cpp
        src/import_bundle_loader.h
        src/import_preview.cpp
        src/import_preview.h
        src/import_types.cpp
        src/import_types.h
    )
    target_include_directories(import-preview-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_compile_definitions(import-preview-test PRIVATE
        RECIPE_SOURCE_ROOT="${CMAKE_CURRENT_SOURCE_DIR}/.."
    )
    target_link_libraries(import-preview-test PRIVATE
        Qt6::Core
        Qt6::CorePrivate
        Qt6::Test
    )
    add_test(NAME import-preview-test COMMAND import-preview-test)
    set_tests_properties(import-preview-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 30
    )

    qt_add_executable(import-controller-test
        tests/import_controller_test.cpp
        src/import_bundle_loader.cpp
        src/import_bundle_loader.h
        src/import_controller.cpp
        src/import_controller.h
        src/import_preview.cpp
        src/import_preview.h
        src/import_types.cpp
        src/import_types.h
    )
    target_include_directories(import-controller-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_compile_definitions(import-controller-test PRIVATE
        RECIPE_SOURCE_ROOT="${CMAKE_CURRENT_SOURCE_DIR}/.."
    )
    target_link_libraries(import-controller-test PRIVATE
        Qt6::Concurrent
        Qt6::Core
        Qt6::CorePrivate
        Qt6::Qml
        Qt6::Test
    )
    add_test(NAME import-controller-test COMMAND import-controller-test)
    set_tests_properties(import-controller-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        TIMEOUT 30
    )

    qt_add_executable(live-import-test
        tests/live_import_test.cpp
        src/import_bundle_loader.cpp
        src/import_bundle_loader.h
        src/import_grpc_executor.cpp
        src/import_grpc_executor.h
        src/import_preview.cpp
        src/import_preview.h
        src/import_types.cpp
        src/import_types.h
        src/qt_grpc_recipe_gateway.cpp
        src/qt_grpc_recipe_gateway.h
        src/recipe_gateway.h
        src/recipe_types.h
    )
    target_include_directories(live-import-test PRIVATE
        "${CMAKE_CURRENT_SOURCE_DIR}/src"
    )
    target_link_libraries(live-import-test PRIVATE
        Qt6::Core
        Qt6::CorePrivate
        Qt6::Grpc
        Qt6::Network
        Qt6::Protobuf
        Qt6::Test
        recipe_qt_proto
    )
    add_test(NAME live-import-test COMMAND live-import-test)
    set_tests_properties(live-import-test PROPERTIES
        ENVIRONMENT_MODIFICATION
            "PATH=path_list_prepend:$<TARGET_FILE_DIR:Qt6::Test>"
        LABELS live
        TIMEOUT 150
    )
endif()
