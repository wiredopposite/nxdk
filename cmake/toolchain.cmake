if(NOT DEFINED ENV{NXDK_DIR})
    set(ENV{NXDK_DIR} "${CMAKE_CURRENT_LIST_DIR}/..")
endif()

if(NOT DEFINED CMAKE_SYSTEM_NAME)
    set(CMAKE_SYSTEM_NAME Generic) 
endif()

if(NOT DEFINED CMAKE_SYSTEM_VERSION)
    set(CMAKE_SYSTEM_VERSION 1)
endif()

set(CMAKE_SYSTEM_PROCESSOR i386)

find_program(_CLANG_PATH clang REQUIRED)
find_program(_CLANGPP_PATH clang++ REQUIRED)
find_program(_LLD_PATH lld-link REQUIRED)
find_program(_NINJA_PATH ninja REQUIRED)

set(CMAKE_C_COMPILER "${_CLANG_PATH}")
set(CMAKE_CXX_COMPILER "${_CLANGPP_PATH}")
set(CMAKE_ASM_COMPILER "${_CLANG_PATH}")
set(CMAKE_LINKER "${_LLD_PATH}")

set(CMAKE_TRY_COMPILE_TARGET_TYPE STATIC_LIBRARY)

# Cmake can overwrite these when they don't match system defaults, 
# they'd have to be set after project() to have final say
set(CMAKE_EXECUTABLE_SUFFIX ".exe")
set(CMAKE_STATIC_LIBRARY_SUFFIX ".lib")
set(CMAKE_SHARED_LIBRARY_SUFFIX ".dll")
set(CMAKE_SHARED_MODULE_SUFFIX ".dll")

set(WIN32 1)
set(NXDK 1)

set(NXDK_C_INCLUDES
    $ENV{NXDK_DIR}/lib/pdclib/include
    $ENV{NXDK_DIR}/lib/pdclib/platform/xbox/include
    $ENV{NXDK_DIR}/lib
    $ENV{NXDK_DIR}/lib/xboxrt/libc_extensions
    $ENV{NXDK_DIR}/lib/winapi
    $ENV{NXDK_DIR}/lib/xboxrt/vcruntime
)

set(CMAKE_C_STANDARD_INCLUDE_DIRECTORIES ${NXDK_C_INCLUDES})
set(CMAKE_CXX_STANDARD_INCLUDE_DIRECTORIES $ENV{NXDK_DIR}/lib/libcxx/include ${NXDK_C_INCLUDES})
set(CMAKE_ASM_STANDARD_INCLUDE_DIRECTORIES
    $ENV{NXDK_DIR}/lib
    $ENV{NXDK_DIR}/lib/xboxrt
)

set(_C_CXX_COMPILER_INIT_FLAGS "\
    -target i386-pc-win32 \
    -march=pentium3 \
    -ffreestanding \
    -nostdlib \
    -fno-builtin \
    -Wno-builtin-macro-redefined \
    -DNXDK \
    -DXBOX \
    -D_XBOX \
    -D__STDC__=1 \
    -U__STDC_NO_THREADS__ \
")

set(CMAKE_C_FLAGS_INIT "${_C_CXX_COMPILER_INIT_FLAGS}")
set(CMAKE_CXX_FLAGS_INIT "${_C_CXX_COMPILER_INIT_FLAGS} -fno-exceptions")
set(CMAKE_ASM_FLAGS_INIT "\
    -target i386-pc-win32 \
    -march=pentium3 \
    -nostdlib \
")

set(CMAKE_EXE_LINKER_FLAGS_INIT "\
    -subsystem:windows \
    -stack:65536 \
    -merge:.edata=.edataxb \
    -base:0x00010000 \
    -fixed \
")

# Debug information format.
# codeview (default): emits CodeView records; lld-link writes a .pdb sidecar.
# dwarf:              emits DWARF sections embedded in the PE/XBE.
# Setting this in the toolchain also prevents CMake from injecting its
# platform-default MSVC-compatible debug flags (--dependent-lib=msvcrtd etc.)
# when clang is invoked from inside a Visual Studio build environment.
set(NXDK_DEBUG_FORMAT "codeview" CACHE STRING
    "Debug info format written into Xbox executables: codeview (PDB) or dwarf (embedded)")
set_property(CACHE NXDK_DEBUG_FORMAT PROPERTY STRINGS "codeview" "dwarf")

if(NXDK_DEBUG_FORMAT STREQUAL "dwarf")
    set(_nxdk_dbg_cflags "-g")
    set(_nxdk_dbg_ldflags "")
else()
    set(_nxdk_dbg_cflags "-g -Xclang -gcodeview")
    set(_nxdk_dbg_ldflags "/debug")
endif()

set(CMAKE_C_FLAGS_DEBUG_INIT            "${_nxdk_dbg_cflags} -O0")
set(CMAKE_CXX_FLAGS_DEBUG_INIT          "${_nxdk_dbg_cflags} -O0")
set(CMAKE_ASM_FLAGS_DEBUG_INIT          "${_nxdk_dbg_cflags}")
set(CMAKE_C_FLAGS_RELWITHDEBINFO_INIT   "-O2 ${_nxdk_dbg_cflags}")
set(CMAKE_CXX_FLAGS_RELWITHDEBINFO_INIT "-O2 ${_nxdk_dbg_cflags}")
set(CMAKE_ASM_FLAGS_RELWITHDEBINFO_INIT "-O2 ${_nxdk_dbg_cflags}")
set(CMAKE_EXE_LINKER_FLAGS_DEBUG_INIT            "${_nxdk_dbg_ldflags}")
set(CMAKE_EXE_LINKER_FLAGS_RELWITHDEBINFO_INIT   "${_nxdk_dbg_ldflags}")

set(CMAKE_MODULE_LINKER_FLAGS_INIT "\
    -subsystem:windows \
    -dll \
")
set(CMAKE_SHARED_LINKER_FLAGS_INIT "\
    -subsystem:windows \
    -dll \
")

set(CMAKE_C_LINK_EXECUTABLE
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_C_LINK_FLAGS> <OBJECTS> /out:<TARGET> <LINK_LIBRARIES>")
set(CMAKE_CXX_LINK_EXECUTABLE
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_CXX_LINK_FLAGS> <OBJECTS> /out:<TARGET> <LINK_LIBRARIES>")
set(CMAKE_ASM_LINK_EXECUTABLE
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_ASM_LINK_FLAGS> <OBJECTS> /out:<TARGET> <LINK_LIBRARIES>")

set(CMAKE_CXX_CREATE_SHARED_LIBRARY
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_CXX_LINK_FLAGS> <OBJECTS> /out:<TARGET> /implib:<TARGET_IMPLIB> <LINK_LIBRARIES>")
set(CMAKE_C_CREATE_SHARED_LIBRARY
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_C_LINK_FLAGS> <OBJECTS> /out:<TARGET> /implib:<TARGET_IMPLIB> <LINK_LIBRARIES>")
set(CMAKE_ASM_CREATE_SHARED_LIBRARY
    "\"${CMAKE_LINKER}\" <LINK_FLAGS> <CMAKE_ASM_LINK_FLAGS> <OBJECTS> /out:<TARGET> /implib:<TARGET_IMPLIB> <LINK_LIBRARIES>")