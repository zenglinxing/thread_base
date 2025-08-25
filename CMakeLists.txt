cmake_minimum_required(VERSION 3.10)

project(thread_base
        VERSION 0.1.0)

set(THREAD_API "C++" CACHE STRING "Thread API.")
set_property(CACHE THREAD_API PROPERTY STRINGS
             "C++"
             "pthread"
             "Windows"
             "C11"
             )

message(STATUS "THREAD API: ${THREAD_API}")

option(ENABLE_TEST "enable test" ON)
option(ENABLE_FORTRAN_MULTITHREAD "enable fortran multithread" OFF)
if (ENABLE_FORTRAN_MULTITHREAD)
    enable_language(Fortran)
    set(SRC_LIST_LIB_THREAD lib/fortran_interface.f90)
endif ()

#aux_source_directory(lib SRC_LIST_THREAD_BASE)
if (${THREAD_API} STREQUAL "C++")
    set(SRC_LIST_LIB_THREAD lib/cpp_thread.cpp ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "pthread")
    set(SRC_LIST_LIB_THREAD lib/pthread.c lib/pthread.cpp ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "Windows")
    set(SRC_LIST_LIB_THREAD lib/win_thread.c lib/win_thread.cpp ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "C11")
    set(SRC_LIST_LIB_THREAD lib/C11.c lib/C11.cpp ${SRC_LIST_LIB_THREAD})
endif ()
add_library(thread_base STATIC ${SRC_LIST_LIB_THREAD})
target_include_directories(thread_base PUBLIC include/)
if (${THREAD_API} STREQUAL "C++")
    target_compile_definitions(thread_base PUBLIC THREAD_API_CPP)
elseif (${THREAD_API} STREQUAL "pthread")
    target_compile_definitions(thread_base PUBLIC THREAD_API_PTHREAD)
    target_link_libraries(thread_base PRIVATE pthread)
elseif (${THREAD_API} STREQUAL "Windows")
    target_compile_definitions(thread_base PUBLIC THREAD_API_WINDOWS)
endif ()

install(TARGETS thread_base
        DESTINATION lib)
install(FILES include/thread_base.h
        DESTINATION include)

if (ENABLE_TEST)
    include(test.cmake)
endif()