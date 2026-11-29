cmake_minimum_required(VERSION 3.21)

file(STRINGS "${CMAKE_CURRENT_SOURCE_DIR}/VERSION" OPEN_CALCULATOR_VERSION LIMIT_COUNT 1)
project(OpenCalculator VERSION ${OPEN_CALCULATOR_VERSION} LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

include(CTest)
include(GNUInstallDirs)

option(CALCULATOR_DEPLOY_QT
    "Install Qt runtime libraries and plugins with the application"
    OFF
)

option(CALCULATOR_SYSTEM_INTEGRATION
    "Install Linux desktop integration and use the system executable name"
    OFF
)

if(CALCULATOR_SYSTEM_INTEGRATION AND (NOT UNIX OR APPLE OR CALCULATOR_DEPLOY_QT))
    message(FATAL_ERROR "System integration requires Linux and system Qt")
endif()

find_package(Qt6 REQUIRED COMPONENTS Widgets)

add_library(CalculatorCore STATIC
    src/core/math/BasicOperations.cpp
    src/core/math/CalculatorError.cpp
    src/core/math/Lexer.cpp
    src/core/math/Parser.cpp
    src/core/math/Evaluator.cpp
)

target_include_directories(CalculatorCore
    PUBLIC
        ${CMAKE_CURRENT_SOURCE_DIR}/src/core/math
)

add_library(CalculatorUi STATIC
    src/ui/CalculatorWindow.cpp
    src/ui/Appearance.cpp
)

target_link_libraries(CalculatorUi PUBLIC CalculatorCore Qt6::Widgets)

add_executable(OpenCalculator
    src/main.cpp
    packaging/linux/icons/branding.qrc
)
set_target_properties(OpenCalculator PROPERTIES AUTORCC ON)

if(WIN32)
    target_sources(OpenCalculator PRIVATE packaging/windows/calculator.rc)
    target_include_directories(OpenCalculator PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/packaging/windows)
endif()

target_link_libraries(OpenCalculator PRIVATE CalculatorUi)

set_target_properties(OpenCalculator PROPERTIES
    WIN32_EXECUTABLE TRUE
)

if(UNIX AND NOT APPLE)
    set_target_properties(OpenCalculator PROPERTIES OUTPUT_NAME open-calculator)
endif()

if(CALCULATOR_SYSTEM_INTEGRATION)
    install(FILES packaging/linux/io.github.Franek2009.OpenCalculator.desktop
        DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
    install(FILES packaging/linux/icons/io.github.Franek2009.OpenCalculator.svg
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
endif()

install(TARGETS OpenCalculator
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(CALCULATOR_SYSTEM_INTEGRATION)
    install(FILES LICENSE README.md third_party/solar/NOTICE.md third_party/solar/CC-BY-4.0.txt
        DESTINATION ${CMAKE_INSTALL_DOCDIR})
    install(FILES docs/SHORTCUTS.md docs/ROADMAP.md docs/MANUAL_TESTING.md docs/REPOSITORY_RENAME.md docs/logo.png docs/screenshot.png DESTINATION ${CMAKE_INSTALL_DOCDIR}/docs)
    install(DIRECTORY docs/screenshots DESTINATION ${CMAKE_INSTALL_DOCDIR}/docs)
    install(FILES third_party/solar/NOTICE.md third_party/solar/CC-BY-4.0.txt DESTINATION ${CMAKE_INSTALL_DOCDIR}/third_party/solar)
else()
    install(FILES LICENSE README.md DESTINATION .)
    install(FILES docs/SHORTCUTS.md docs/ROADMAP.md docs/MANUAL_TESTING.md docs/REPOSITORY_RENAME.md docs/logo.png docs/screenshot.png DESTINATION docs)
    install(DIRECTORY docs/screenshots DESTINATION docs)
    install(FILES third_party/solar/NOTICE.md third_party/solar/CC-BY-4.0.txt DESTINATION third_party/solar)
    install(FILES third_party/solar/NOTICE.md third_party/solar/CC-BY-4.0.txt DESTINATION licenses/SolarIcons)
endif()

if(CALCULATOR_DEPLOY_QT)
    if(Qt6_VERSION VERSION_LESS 6.5)
        message(FATAL_ERROR
            "CALCULATOR_DEPLOY_QT requires Qt 6.5 or newer"
        )
    endif()

    if(UNIX AND NOT APPLE)
        set_target_properties(OpenCalculator PROPERTIES
            INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}"
        )
    endif()

    qt_finalize_target(OpenCalculator)
    qt_generate_deploy_app_script(
        TARGET OpenCalculator
        OUTPUT_SCRIPT calculator_deploy_script
        NO_TRANSLATIONS
    )
    install(SCRIPT ${calculator_deploy_script})
endif()

if(BUILD_TESTING)
    if(CALCULATOR_SYSTEM_INTEGRATION)
        add_test(NAME LinuxInstallIntegration
            COMMAND ${CMAKE_COMMAND}
                -DBUILD_DIR=${CMAKE_BINARY_DIR}
                -DSTAGE_DIR=${CMAKE_BINARY_DIR}/integration-stage
                -DBINDIR=${CMAKE_INSTALL_BINDIR}
                -DDATADIR=${CMAKE_INSTALL_DATADIR}
                -DDOCDIR=${CMAKE_INSTALL_DOCDIR}
                -P ${CMAKE_CURRENT_SOURCE_DIR}/tests/integration/InstallTest.cmake)
    endif()
    find_package(Qt6 REQUIRED COMPONENTS Test)
    find_package(Catch2 3 REQUIRED)

    add_executable(CalculatorTests
        tests/BasicOperationsTests.cpp
        tests/LexerTests.cpp
        tests/ParserTests.cpp
        tests/EvaluatorTests.cpp
        tests/CalculationPipelineTests.cpp
    )

    target_link_libraries(CalculatorTests
        PRIVATE
            CalculatorCore
            Catch2::Catch2WithMain
    )

    include(Catch)
    catch_discover_tests(CalculatorTests)

    add_executable(AppearanceProbe tests/AppearanceProbe.cpp)
    target_link_libraries(AppearanceProbe PRIVATE CalculatorUi Qt6::Widgets)

    add_executable(UiScreenshots tests/UiScreenshots.cpp)
    target_link_libraries(UiScreenshots PRIVATE CalculatorUi Qt6::Widgets)

    add_executable(CalculatorUiTests
        tests/CalculatorWindowTests.cpp
        packaging/linux/icons/branding.qrc
    )

    add_dependencies(CalculatorUiTests AppearanceProbe)

    target_link_libraries(CalculatorUiTests
        PRIVATE
            CalculatorUi
            Qt6::Test
    )

    set_target_properties(CalculatorUiTests PROPERTIES AUTOMOC ON AUTORCC ON)

    add_test(NAME CalculatorUiTests COMMAND CalculatorUiTests)
    set_tests_properties(CalculatorUiTests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME="
    )
endif()
