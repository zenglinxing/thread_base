#[[ coding: utf-8
Author:     Lin-Xing Zeng
License:    MIT
#]]
cmake_minimum_required(VERSION 3.10)

project(thread_base
        LANGUAGES C
        VERSION 0.1.1)

set(CMAKE_Fortran_MODULE_DIRECTORY "${CMAKE_BINARY_DIR}/fortran-modules")
file(MAKE_DIRECTORY ${CMAKE_Fortran_MODULE_DIRECTORY})
include_directories(${CMAKE_Fortran_MODULE_DIRECTORY})

set(THREAD_API "C++" CACHE STRING "Thread API.")
set_property(CACHE THREAD_API PROPERTY STRINGS
             "C++"
             "pthread"
             "Windows"
             "C standard"
             )
if (${THREAD_API} STREQUAL "C++")
    enable_language(CXX)
    set(CMAKE_CXX_STANDARD 20)
endif ()

message(STATUS "THREAD API: ${THREAD_API}")

option(ENABLE_TEST "enable test" ON)
option(ENABLE_FORTRAN_MULTITHREAD "enable fortran multithread" OFF)
if (ENABLE_FORTRAN_MULTITHREAD)
    enable_language(Fortran)
    set(SRC_LIST_LIB_THREAD lib/fortran_interface.f90)
endif ()

# check thread sizes
if (${THREAD_API} STREQUAL "C++")
	set(CHECK_SIZE_SRC "check/cpp.cpp")
elseif(${THREAD_API} STREQUAL "pthread")
	set(CHECK_SIZE_SRC "check/pthread.c")
elseif(${THREAD_API} STREQUAL "Windows")
	set(CHECK_SIZE_SRC "check/windows.c")
elseif(${THREAD_API} STREQUAL "C standard")
	set(CHECK_SIZE_SRC "check/c_standard.c")
endif ()

file(COPY ${CHECK_SIZE_SRC} DESTINATION ${CMAKE_CURRENT_BINARY_DIR}/check/)
try_run(
	CHECK_SIZE_RUN_RESULT CHECK_SIZE_COMPILE_RESULT
	${CMAKE_CURRENT_BINARY_DIR}
	${CMAKE_CURRENT_BINARY_DIR}/${CHECK_SIZE_SRC}
	RUN_OUTPUT_VARIABLE THREAD_SIZES
)
if (CHECK_SIZE_COMPILE_RESULT AND CHECK_SIZE_RUN_RESULT EQUAL 0)
	message(STATUS "successfully compiled the check size file.")
else()
	message(FATAL_ERROR "unable to compile through thread api: ${THREAD_API}, you may try another api.")
endif ()

list(GET THREAD_SIZES 0 THREAD_SIZE)
message(STATUS "size - thread: ${THREAD_SIZE}")
list(GET THREAD_SIZES 1 MUTEX_SIZE)
message(STATUS "size - mutex: ${MUTEX_SIZE}")
list(GET THREAD_SIZES 2 MUTEX_SHARED_SIZE)
message(STATUS "size - mutex shared: ${MUTEX_SHARED_SIZE}")
list(GET THREAD_SIZES 3 CONDTION_VARIABLE_SIZE)
message(STATUS "size - condition variable: ${CONDTION_VARIABLE_SIZE}")
list(GET THREAD_SIZES 4 RWLOCK_SIZE)
if (${THREAD_API} STREQUAL "C standard")
    math(EXPR RWLOCK_SIZE "${MUTEX_SIZE} + ${CONDTION_VARIABLE_SIZE}")
endif ()
message(STATUS "size - read-write lock: ${RWLOCK_SIZE}")
list(GET THREAD_SIZES 5 SEMAPHORE_SIZE)
message(STATUS "size - semaphore: ${SEMAPHORE_SIZE}")

# this is to configure the config.h file
configure_file(include/config.h.in ${CMAKE_CURRENT_BINARY_DIR}/include/config.h)

#aux_source_directory(lib SRC_LIST_THREAD_BASE)
if (${THREAD_API} STREQUAL "C++")
    set(SRC_LIST_LIB_THREAD lib/cpp_thread.cpp ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "pthread")
    set(SRC_LIST_LIB_THREAD lib/pthread.c ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "Windows")
    set(SRC_LIST_LIB_THREAD lib/win_thread.c ${SRC_LIST_LIB_THREAD})
elseif (${THREAD_API} STREQUAL "C standard")
    set(SRC_LIST_LIB_THREAD lib/C_standard.c ${SRC_LIST_LIB_THREAD})
endif ()
add_library(thread_base STATIC ${SRC_LIST_LIB_THREAD})
target_include_directories(thread_base PUBLIC include/ ${CMAKE_CURRENT_BINARY_DIR}/include)
if (${THREAD_API} STREQUAL "C++")
    target_compile_definitions(thread_base PUBLIC THREAD_API_CPP)
elseif (${THREAD_API} STREQUAL "pthread")
    target_compile_definitions(thread_base PUBLIC THREAD_API_PTHREAD)
    target_link_libraries(thread_base PRIVATE pthread)
elseif (${THREAD_API} STREQUAL "Windows")
    target_compile_definitions(thread_base PUBLIC THREAD_API_WINDOWS)
endif ()

# install
install(TARGETS thread_base
        DESTINATION lib)
install(FILES include/thread_base.h
              ${CMAKE_CURRENT_BINARY_DIR}/include/config.h
        DESTINATION include/thread_base)
if (ENABLE_FORTRAN_MULTITHREAD)
install(FILES ${CMAKE_Fortran_MODULE_DIRECTORY}/thread_base.mod
        DESTINATION include/thread_base)
endif ()

set(INCLUDE_DIRS include)
set(LIBRARIES thread_base)
set(LIB_DIR lib)

include(CMakePackageConfigHelpers)

write_basic_package_version_file(
    ${PROJECT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake
    VERSION ${CMAKE_PROJECT_VERSION}
    COMPATIBILITY SameMajorVersion)
configure_package_config_file(
    ${PROJECT_SOURCE_DIR}/${PROJECT_NAME}Config.cmake.in
    ${PROJECT_BINARY_DIR}/${PROJECT_NAME}Config.cmake
    INSTALL_DESTINATION lib/cmake/thread_base
    PATH_VARS INCLUDE_DIRS LIBRARIES LIB_DIR
    INSTALL_PREFIX ${CMAKE_INSTALL_PREFIX}
)

install(
    FILES ${PROJECT_BINARY_DIR}/${PROJECT_NAME}ConfigVersion.cmake ${PROJECT_BINARY_DIR}/${PROJECT_NAME}Config.cmake
    DESTINATION lib/cmake/thread_base
)

# test
if (ENABLE_TEST)
    include(test.cmake)
endif()