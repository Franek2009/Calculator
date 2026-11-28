cmake_minimum_required(VERSION 3.21)

project(Calculator LANGUAGES CXX)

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
)

target_link_libraries(CalculatorUi PUBLIC CalculatorCore Qt6::Widgets)

add_executable(Calculator
    src/main.cpp
)

if(WIN32)
    target_sources(Calculator PRIVATE packaging/windows/calculator.rc)
    target_include_directories(Calculator PRIVATE ${CMAKE_CURRENT_SOURCE_DIR}/packaging/windows)
endif()

target_link_libraries(Calculator PRIVATE CalculatorUi)

set_target_properties(Calculator PROPERTIES
    WIN32_EXECUTABLE TRUE
)

if(CALCULATOR_SYSTEM_INTEGRATION)
    set_target_properties(Calculator PROPERTIES OUTPUT_NAME franek-calculator)
    install(FILES packaging/linux/io.github.Franek2009.Calculator.desktop
        DESTINATION ${CMAKE_INSTALL_DATADIR}/applications)
    install(FILES packaging/linux/io.github.Franek2009.Calculator.svg
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps)
endif()

install(TARGETS Calculator
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)

if(CALCULATOR_SYSTEM_INTEGRATION)
    install(FILES LICENSE README.md
        DESTINATION ${CMAKE_INSTALL_DOCDIR})
else()
    install(FILES LICENSE README.md DESTINATION .)
endif()

if(CALCULATOR_DEPLOY_QT)
    if(Qt6_VERSION VERSION_LESS 6.5)
        message(FATAL_ERROR
            "CALCULATOR_DEPLOY_QT requires Qt 6.5 or newer"
        )
    endif()

    if(UNIX AND NOT APPLE)
        set_target_properties(Calculator PROPERTIES
            INSTALL_RPATH "$ORIGIN/../${CMAKE_INSTALL_LIBDIR}"
        )
    endif()

    qt_finalize_target(Calculator)
    qt_generate_deploy_app_script(
        TARGET Calculator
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

    add_executable(CalculatorUiTests
        tests/CalculatorWindowTests.cpp
    )

    target_link_libraries(CalculatorUiTests
        PRIVATE
            CalculatorUi
            Qt6::Test
    )

    set_target_properties(CalculatorUiTests PROPERTIES AUTOMOC ON)

    add_test(NAME CalculatorUiTests COMMAND CalculatorUiTests)
    set_tests_properties(CalculatorUiTests PROPERTIES
        ENVIRONMENT "QT_QPA_PLATFORM=offscreen;QT_QPA_PLATFORMTHEME="
    )
endif()
