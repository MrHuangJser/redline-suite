cmake_minimum_required(VERSION 3.24)
project(RedlineSuite VERSION 1.0.9 LANGUAGES CXX)

set(VISE_SDK_INCLUDE_DIR "" CACHE PATH
    "Path to VISE sdk/include containing vise.h and vise.hpp")

if(NOT TARGET vise::sdk_cpp)
    find_package(VISE 0.1 CONFIG QUIET)
endif()

if(NOT TARGET vise::sdk_cpp)
    if(VISE_SDK_INCLUDE_DIR STREQUAL "")
        foreach(_candidate
            "${CMAKE_CURRENT_SOURCE_DIR}/include"
            "${CMAKE_CURRENT_SOURCE_DIR}/../VISE/sdk/include"
        )
            get_filename_component(_abs_candidate "${_candidate}" ABSOLUTE)
            if(EXISTS "${_abs_candidate}/vise.hpp" AND EXISTS "${_abs_candidate}/vise.h")
                set(VISE_SDK_INCLUDE_DIR "${_abs_candidate}")
                break()
            endif()
        endforeach()
    endif()

    if(NOT EXISTS "${VISE_SDK_INCLUDE_DIR}/vise.hpp" OR NOT EXISTS "${VISE_SDK_INCLUDE_DIR}/vise.h")
        message(FATAL_ERROR
            "Could not locate VISE SDK headers (vise.h + vise.hpp). "
            "Pass -DVISE_SDK_INCLUDE_DIR=<path/to/VISE/sdk/include>.")
    endif()

    add_library(redline_vise_sdk_local INTERFACE)
    target_include_directories(redline_vise_sdk_local INTERFACE "${VISE_SDK_INCLUDE_DIR}")
    target_compile_features(redline_vise_sdk_local INTERFACE cxx_std_20)
    add_library(vise::sdk_cpp ALIAS redline_vise_sdk_local)
endif()

if(WIN32)
    set(_plugin_suffix ".asi")
else()
    set(_plugin_suffix ".so")
endif()

function(configure_redline_plugin target_name source_file)
    add_library(${target_name} MODULE "${source_file}")
    target_include_directories(${target_name} PRIVATE "${CMAKE_CURRENT_SOURCE_DIR}/src")
    target_link_libraries(${target_name} PRIVATE vise::sdk_cpp)
    target_compile_features(${target_name} PRIVATE cxx_std_20)
    target_compile_definitions(${target_name} PRIVATE _CRT_SECURE_NO_WARNINGS)

    set_target_properties(${target_name} PROPERTIES
        CXX_EXTENSIONS OFF
        MSVC_RUNTIME_LIBRARY "MultiThreaded$<$<CONFIG:Debug>:Debug>"
        PREFIX ""
        OUTPUT_NAME "${target_name}"
        SUFFIX "${_plugin_suffix}"
        LIBRARY_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/plugins"
        RUNTIME_OUTPUT_DIRECTORY "${CMAKE_CURRENT_BINARY_DIR}/plugins"
        LIBRARY_OUTPUT_DIRECTORY_RELEASE "${CMAKE_CURRENT_BINARY_DIR}/plugins"
        RUNTIME_OUTPUT_DIRECTORY_RELEASE "${CMAKE_CURRENT_BINARY_DIR}/plugins"
        LIBRARY_OUTPUT_DIRECTORY_DEBUG "${CMAKE_CURRENT_BINARY_DIR}/plugins-debug"
        RUNTIME_OUTPUT_DIRECTORY_DEBUG "${CMAKE_CURRENT_BINARY_DIR}/plugins-debug"
    )

    if(MSVC)
        target_compile_options(${target_name} PRIVATE /W3 /permissive- /utf-8 /EHsc)
    else()
        target_compile_options(${target_name} PRIVATE -Wall -Wextra -Wpedantic)
    endif()
endfunction()

configure_redline_plugin(Spool "src/plugin.cpp")
configure_redline_plugin(EngineToneMotion "src/motion.cpp")

if(WIN32)
    target_link_libraries(Spool PRIVATE user32 ole32 winmm gdi32)
    target_link_libraries(EngineToneMotion PRIVATE ole32)
endif()
