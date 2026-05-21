cmake_minimum_required(VERSION 3.22.1)  # Compatible with NDK r25+

# 16 KB Page Size Defines (bypasses Gradle entirely)
add_definitions(-D__PAGE_SIZE__=16384)
add_definitions(-DANDROID_ARM64_PAGE_SIZE=16384)

# Compiler flags for C/C++
set(CMAKE_C_FLAGS "${CMAKE_C_FLAGS} -z max-page-size=16384")
set(CMAKE_CXX_FLAGS "${CMAKE_CXX_FLAGS} -z max-page-size=16384")

# Linker flags for shared libraries (.so files)
set(CMAKE_SHARED_LINKER_FLAGS "${CMAKE_SHARED_LINKER_FLAGS} -z max-page-size=16384")

# Project and library setup
project("pcfitment-native")  # Change to your lib name, e.g., "native-lib"

# Add your native library
add_library(  # Library name (outputs libpcfitment-native.so)
        pcfitment-native  # Match the project name above
        SHARED
        # List ALL your .c/.cpp files here. If no natives yet, add a dummy one for testing
        # native-lib.cpp  # Example: Replace with your files, e.g., main.cpp
)

# Include Android headers if needed
include_directories(${ANDROID_NDK}/sources/android/native_app_glue)

# Link required libraries (e.g., Android log for debugging)
find_library(log-lib log)
target_link_libraries(  # Link to your lib
        pcfitment-native
        ${log-lib}
)