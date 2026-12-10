# ==========================================================================
#                ____  _ _   _____   __  ______
#                | __ )(_) |_|_   _|__\ \/ / ___|___  _ ____   __
#                |  _ \| | '_ \| |/ _ \  / |   / _ \| '_ \ \ / /
#                | |_) | | |_) | |  __//  \ |__| (_) | | | \ V /
#                |____/|_|_.__/|_|\___/_/\_\____\___/|_| |_|\_/
#
#                          ---  BibTeX Converter  ---
#                   https://www.nntb.no/~dreibh/bibtexconv/
# ==========================================================================
#
# BibTeX Converter
# Copyright (C) 2010-2026 by Thomas Dreibholz
#
# This program is free software: you can redistribute it and/or modify
# it under the terms of the GNU General Public License as published by
# the Free Software Foundation, either version 3 of the License, or
# (at your option) any later version.
#
# This program is distributed in the hope that it will be useful,
# but WITHOUT ANY WARRANTY; without even the implied warranty of
# MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
# GNU General Public License for more details.
#
# You should have received a copy of the GNU General Public License
# along with this program.  If not, see <http://www.gnu.org/licenses/>.
#
# Contact: thomas.dreibholz@gmail.com

CMAKE_MINIMUM_REQUIRED(VERSION 3.10)
SET(BUILD_MAJOR "2")
SET(BUILD_MINOR "2")
SET(BUILD_PATCH "6")
STRING(REGEX MATCH "^[0-9]+(\\.[0-9]+)?(\\.[0-9]+)?(\\.[0-9]+)?" CMAKE_COMPAT_VERSION "${BUILD_MAJOR}.${BUILD_MINOR}.${BUILD_PATCH}")
PROJECT(bibtexconv
        VERSION      "${CMAKE_COMPAT_VERSION}"
        LANGUAGES    C CXX
        HOMEPAGE_URL "https://www.nntb.no/~dreibh/bibtexconv")
SET(PROJECT_SOURCE_URL     "https://github.com/dreibh/bibtexconv")
SET(PROJECT_BUGTRACKER_URL "https://github.com/dreibh/bibtexconv/issues")
SET(PROJECT_COPYRIGHT      "Copyright (C) 2010-2026 by Thomas Dreibholz")


#############################################################################
#### CMAKE INCLUDES                                                      ####
#############################################################################

INCLUDE(CheckCCompilerFlag)
INCLUDE(CheckCSourceCompiles)
INCLUDE(CheckCSourceRuns)
INCLUDE(CheckIncludeFile)
INCLUDE(CheckStructHasMember)
INCLUDE(CheckSymbolExists)
INCLUDE(GNUInstallDirs)


#############################################################################
#### TESTING                                                             ####
#############################################################################

INCLUDE(CTest)


#############################################################################
#### PACKAGING                                                           ####
#############################################################################

SET(CPACK_SOURCE_GENERATOR "TXZ")
SET(CPACK_SOURCE_PACKAGE_FILE_NAME
    "${CMAKE_PROJECT_NAME}-${BUILD_MAJOR}.${BUILD_MINOR}.${BUILD_PATCH}")
SET(CPACK_SOURCE_IGNORE_FILES "\\\\.git;\\\\.swp$;~$;\\\\.\\\\#;/\\\\#")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "^${PROJECT_SOURCE_DIR}/${CMAKE_PROJECT_NAME}[_-]")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "\\\\.make$|\\\\.log$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/CMakeCache\\\\.txt$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/(CMakeFiles|CMakeScripts|_CPack_Packages)/")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/LC_MESSAGES/|\\\\.pot$|\\\\.merged\\\\.po$|\\\\.g?mo$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/package-version\\\\.h$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/packaging\\\\.conf$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "^${PROJECT_SOURCE_DIR}/(po.*/|src.*/|)Makefile$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "/(cmake_install|CTestTestfile)\\\\.cmake$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "^${PROJECT_SOURCE_DIR}/[^/]*\\\\.cmake$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "^${PROJECT_SOURCE_DIR}/DartConfiguration\\\\.tcl$")
LIST(APPEND CPACK_SOURCE_IGNORE_FILES "^${PROJECT_SOURCE_DIR}/Testing/")
INCLUDE(CPack)

ADD_CUSTOM_TARGET(dist COMMAND ${CMAKE_MAKE_PROGRAM} clean package_source)


#############################################################################
#### UNINSTALL                                                           ####
#############################################################################

IF(NOT TARGET uninstall)
   CONFIGURE_FILE(
      "${CMAKE_CURRENT_SOURCE_DIR}/cmake/cmake-uninstall.cmake.in"
      "${CMAKE_CURRENT_BINARY_DIR}/cmake-uninstall.cmake"
      @ONLY)

   ADD_CUSTOM_TARGET(uninstall
      COMMAND ${CMAKE_COMMAND} -P ${CMAKE_CURRENT_BINARY_DIR}/cmake-uninstall.cmake)
ENDIF()


#############################################################################
#### OS-DEPENDENT                                                        ####
#############################################################################

IF (CMAKE_SYSTEM_NAME MATCHES "Linux")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "FreeBSD")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "NetBSD")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
   IF(NOT DEFINED CMAKE_INSTALL_RPATH_USE_LINK_PATH)
      SET(CMAKE_INSTALL_RPATH_USE_LINK_PATH ON)
   ENDIF()
   # SET(CMAKE_INSTALL_RPATH "${CMAKE_INSTALL_FULL_LIBDIR}")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "OpenBSD")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "SunOS")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "GNU")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSEIF (CMAKE_SYSTEM_NAME MATCHES "Darwin")
   MESSAGE(STATUS "${CMAKE_SYSTEM_NAME} supported")
ELSE()
   MESSAGE(FATAL_ERROR "${CMAKE_SYSTEM_NAME} not supported (yet?)")
ENDIF()


#############################################################################
#### OPTIONS                                                             ####
#############################################################################

OPTION(WITH_BIBTEXCONV     "Build BibTeXConv"            ON)
OPTION(WITH_BIBTEXCONV_ODT "Include BibTeXConv-ODT tool" ON)
OPTION(WITH_IETF2BIBTEX    "Include IETF2BibTeX tool"    ON)
OPTION(WITH_EXAMPLES       "Include examples"            ON)

IF (WITH_BIBTEXCONV_ODT)
   IF (NOT WITH_BIBTEXCONV)
      MESSAGE(FATAL_ERROR "WITH_BIBTEXCONV must be enabled when including bibtexconv-odt (WITH_BIBTEXCONV_ODT)!")
   ENDIF()
ENDIF()


#############################################################################
#### REQUIREMENTS                                                        ####
#############################################################################

IF (WITH_BIBTEXCONV)
   # ====== Threads =========================================================
   FIND_PACKAGE(Threads REQUIRED)

   # ====== Bison and Flex ==================================================
   LIST(APPEND CMAKE_PREFIX_PATH "/opt/homebrew/opt/bison" "/usr/local/opt/bison")
   FIND_PACKAGE(BISON 3.0)
   IF (NOT BISON_FOUND)
      MESSAGE(FATAL_ERROR "Cannot find Bison >= 3.0! Try:\n"
              " * Ubuntu/Debian: sudo apt install -y bison\n"
              " * Fedora:        sudo dnf install -y bison\n"
              " * OpenSUSE:      sudo zypper install -y bison\n"
              " * Alpine:        sudo apk add bison\n"
              " * FreeBSD:       sudo pkg install -y bison\n"
              " * NetBSD:        sudo pkgin -y install bison\n"
              " * OpenBSD:       sudo pkg_add bison\n"
              " * Solaris:       sudo pkg install bison\n"
              " * Apple:         brew install bison")
   ENDIF()

   FIND_PACKAGE(FLEX)
   IF (NOT FLEX_FOUND)
      MESSAGE(FATAL_ERROR "Cannot find Flex! Try:\n"
              " * Ubuntu/Debian: sudo apt install -y flex\n"
              " * Fedora:        sudo dnf install -y flex\n"
              " * OpenSUSE:      sudo zypper install -y flex\n"
              " * Alpine:        sudo apk add flex\n"
              " * FreeBSD:       sudo pkg install -y flex\n"
              " * NetBSD:        sudo pkgin -y install flex\n"
              " * OpenBSD:       (should be installed by default)\n"
              " * Solaris:       sudo pkg install flex\n"
              " * Apple:         brew install flex")
   ENDIF()

   # ====== libcurl =========================================================
   FIND_PACKAGE(CURL)
   IF (CURL_FOUND)
      MESSAGE(STATUS "cURL found:")
      MESSAGE(STATUS " CURL_INCLUDE_DIRS: ${CURL_INCLUDE_DIRS}")
      MESSAGE(STATUS " CURL_LIBRARIES:    ${CURL_LIBRARIES}")
   ELSE()
      MESSAGE(FATAL_ERROR "Cannot find cURL! Try:\n"
              " * Ubuntu/Debian: sudo apt install -y libcurl4-openssl-dev\n"
              " * Fedora:        sudo dnf install -y libcurl-devel\n"
              " * OpenSUSE:      sudo zypper install -y libcurl-devel\n"
              " * Alpine:        sudo apk add curl-dev\n"
              " * FreeBSD:       sudo pkg install -y curl\n"
              " * NetBSD:        sudo pkgin -y install curl\n"
              " * OpenBSD:       sudo pkg_add curl\n"
              " * Solaris:       sudo pkg install curl\n"
              " * Apple:         brew install curl")
   ENDIF()

   # ====== libcrypto (for MD5 computation) =================================
   IF(CMAKE_SYSTEM_NAME STREQUAL "SunOS")
      IF(EXISTS "/usr/openssl/3")
         SET(OPENSSL_ROOT_DIR "/usr/openssl/3")
      ENDIF()
   ENDIF()

   FIND_PACKAGE(OpenSSL)
   IF (OpenSSL_FOUND)
      MESSAGE(STATUS "OpenSSL found:")
      MESSAGE(STATUS " OPENSSL_INCLUDE_DIR: ${OPENSSL_INCLUDE_DIR}")
      MESSAGE(STATUS " OPENSSL_LIBRARIES:   ${OPENSSL_LIBRARIES}")
   ELSE()
      MESSAGE(FATAL_ERROR "Cannot find OpenSSL! Try:\n"
              " * Ubuntu/Debian: sudo apt install -y libssl-dev\n"
              " * Fedora:        sudo dnf install -y openssl-devel\n"
              " * OpenSUSE:      sudo zypper install -y libopenssl-devel\n"
              " * Alpine:        sudo apk add openssl-dev\n"
              " * FreeBSD:       sudo pkg install -y openssl\n"
              " * NetBSD:        sudo pkgin -y install openssl\n"
              " * OpenBSD:       sudo pkg_add openssl\n"
              " * Solaris:       sudo pkg install openssl\n"
              " * Apple:         brew install openssl")
   ENDIF()
ENDIF()


#############################################################################
#### TEST REQUIREMENTS                                                   ####
#############################################################################

IF (BUILD_TESTING AND (WITH_BIBTEXCONV OR WITH_BIBTEXCONV_ODT OR WITH_IETF2BIBTEX))
   SET(TOOL_SEARCH_PATHS /bin /usr/bin /usr/local/bin /usr/pkg/bin /opt/homebrew/bin)

   IF (WITH_BIBTEXCONV)
      # ====== Bash (required by bibtexconv-odt and example tests) ==========
      FIND_PROGRAM(BASH bash PATHS ${TOOL_SEARCH_PATHS})
      IF (BASH)
         EXECUTE_PROCESS(COMMAND "${BASH}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE BASH_OUTPUT
                         ERROR_VARIABLE BASH_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" BASH_VERSION "${BASH_OUTPUT}")
         IF (NOT BASH_VERSION)
            SET(BASH_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "Bash found: ${BASH} (version ${BASH_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find Bash! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y bash\n"
                 " * Fedora:        sudo dnf install -y bash\n"
                 " * OpenSUSE:      sudo zypper install -y bash\n"
                 " * Alpine:        sudo apk add bash\n"
                 " * FreeBSD:       sudo pkg install -y bash\n"
                 " * NetBSD:        sudo pkgin -y install bash\n"
                 " * OpenBSD:       sudo pkg_add bash\n"
                 " * Solaris:       sudo pkg install shell/bash\n"
                 " * Apple:         brew install bash")
      ENDIF()

      # ====== xmllint ======================================================
      FIND_PROGRAM(XMLLINT xmllint PATHS ${TOOL_SEARCH_PATHS})
      IF (XMLLINT)
         EXECUTE_PROCESS(COMMAND "${XMLLINT}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE XMLLINT_OUTPUT
                         ERROR_VARIABLE XMLLINT_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         SET(XMLLINT_VERSION "")
         IF (XMLLINT_OUTPUT MATCHES "libxml version ([0-9]+)([0-9][0-9])([0-9][0-9])")
            SET(XMLLINT_MAJOR "${CMAKE_MATCH_1}")
            SET(XMLLINT_MINOR "${CMAKE_MATCH_2}")
            SET(XMLLINT_PATCH "${CMAKE_MATCH_3}")
            STRING(REGEX REPLACE "^0([0-9])" "\\1" XMLLINT_MINOR "${XMLLINT_MINOR}")
            STRING(REGEX REPLACE "^0([0-9])" "\\1" XMLLINT_PATCH "${XMLLINT_PATCH}")
            SET(XMLLINT_VERSION "${XMLLINT_MAJOR}.${XMLLINT_MINOR}.${XMLLINT_PATCH}")
         ELSE()
            STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+|[0-9]+)" XMLLINT_VERSION "${XMLLINT_OUTPUT}")
         ENDIF()
         IF (NOT XMLLINT_VERSION)
            SET(XMLLINT_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "xmllint found: ${XMLLINT} (version ${XMLLINT_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find xmllint! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y libxml2-utils\n"
                 " * Fedora:        sudo dnf install -y libxml2\n"
                 " * OpenSUSE:      sudo zypper install -y libxml2-tools\n"
                 " * Alpine:        sudo apk add libxml2-utils\n"
                 " * FreeBSD:       sudo pkg install -y libxml2\n"
                 " * NetBSD:        sudo pkgin -y install libxml2\n"
                 " * OpenBSD:       sudo pkg_add libxml\n"
                 " * Solaris:       sudo pkg install library/libxml2\n"
                 " * Apple:         brew install libxml2")
      ENDIF()

      # ====== File (required for URL MIME-type checks) =====================
      FIND_PROGRAM(FILE file PATHS ${TOOL_SEARCH_PATHS})
      IF (FILE)
         EXECUTE_PROCESS(COMMAND "${FILE}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE FILE_OUTPUT
                         ERROR_VARIABLE FILE_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" FILE_VERSION "${FILE_OUTPUT}")
         IF (NOT FILE_VERSION)
            SET(FILE_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "File found: ${FILE} (version ${FILE_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find File! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y file\n"
                 " * Fedora:        sudo dnf install -y file\n"
                 " * OpenSUSE:      sudo zypper install -y file\n"
                 " * Alpine:        sudo apk add file\n"
                 " * FreeBSD:       sudo pkg install -y file\n"
                 " * NetBSD:        sudo pkgin -y install file\n"
                 " * OpenBSD:       (should be installed by default)\n"
                 " * Solaris:       (should be installed by default)\n"
                 " * Apple:         brew install file-formula")
      ENDIF()

      # ====== PDFInfo (required for PDF URL metadata checks) ===============
      FIND_PROGRAM(PDFINFO pdfinfo PATHS ${TOOL_SEARCH_PATHS})
      IF (PDFINFO)
         EXECUTE_PROCESS(COMMAND "${PDFINFO}" -v
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE PDFINFO_OUTPUT
                         ERROR_VARIABLE PDFINFO_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" PDFINFO_VERSION "${PDFINFO_OUTPUT}")
         IF (NOT PDFINFO_VERSION)
            SET(PDFINFO_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "PDFInfo found: ${PDFINFO} (version ${PDFINFO_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find PDFInfo! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y poppler-utils\n"
                 " * Fedora:        sudo dnf install -y poppler-utils\n"
                 " * OpenSUSE:      sudo zypper install -y poppler-tools\n"
                 " * Alpine:        sudo apk add poppler-utils\n"
                 " * FreeBSD:       sudo pkg install -y poppler-utils\n"
                 " * NetBSD:        sudo pkgin -y install poppler-utils\n"
                 " * OpenBSD:       sudo pkg_add poppler-utils\n"
                 " * Solaris:       sudo pkg install library/libpoppler\n"
                 " * Apple:         brew install poppler")
      ENDIF()
   ENDIF()

   IF (WITH_BIBTEXCONV_ODT)
      # ====== Enhanced/GNU getopt (required by bibtexconv-odt) =============
      SET(GETOPT_HINTS
          /opt/homebrew/opt/gnu-getopt/bin
          /usr/local/opt/gnu-getopt/bin
          /usr/gnu/bin
          /usr/pkg/bin
          /usr/local/bin)
      FIND_PROGRAM(GETOPT
                   NAMES gnugetopt getopt
                   HINTS ${GETOPT_HINTS}
                   PATHS ${TOOL_SEARCH_PATHS})
      SET(ENHANCED_GETOPT_FOUND FALSE)
      IF (GETOPT)
         EXECUTE_PROCESS(COMMAND "${GETOPT}" -T
                         INPUT_FILE /dev/null
                         RESULT_VARIABLE GETOPT_TEST_RESULT
                         OUTPUT_QUIET
                         ERROR_QUIET
                         TIMEOUT 5)
         IF ("${GETOPT_TEST_RESULT}" STREQUAL "4")
            SET(ENHANCED_GETOPT_FOUND TRUE)
         ELSE()
            UNSET(GETOPT CACHE)
            FIND_PROGRAM(GETOPT
                         NAMES gnugetopt getopt
                         PATHS ${GETOPT_HINTS}
                         NO_DEFAULT_PATH)
            IF (GETOPT)
               EXECUTE_PROCESS(COMMAND "${GETOPT}" -T
                               INPUT_FILE /dev/null
                               RESULT_VARIABLE GETOPT_TEST_RESULT
                               OUTPUT_QUIET
                               ERROR_QUIET
                               TIMEOUT 5)
               IF ("${GETOPT_TEST_RESULT}" STREQUAL "4")
                  SET(ENHANCED_GETOPT_FOUND TRUE)
               ENDIF()
            ENDIF()
         ENDIF()
      ENDIF()
      IF (ENHANCED_GETOPT_FOUND)
         EXECUTE_PROCESS(COMMAND "${GETOPT}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE GETOPT_OUTPUT
                         ERROR_VARIABLE GETOPT_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" GETOPT_VERSION "${GETOPT_OUTPUT}")
         IF (NOT GETOPT_VERSION)
            SET(GETOPT_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "GNU getopt found: ${GETOPT} (version ${GETOPT_VERSION})")
      ELSE()
         UNSET(GETOPT CACHE)
         MESSAGE(FATAL_ERROR "Cannot find enhanced/GNU getopt! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y util-linux\n"
                 " * Fedora:        sudo dnf install -y util-linux\n"
                 " * OpenSUSE:      sudo zypper install -y util-linux\n"
                 " * Alpine:        sudo apk add util-linux-misc\n"
                 " * FreeBSD:       sudo pkg install -y getopt\n"
                 " * NetBSD:        sudo pkgin -y install getopt\n"
                 " * OpenBSD:       sudo pkg_add gnugetopt\n"
                 " * Solaris:       sudo pkg install shell/gnu-getopt\n"
                 " * Apple:         brew install gnu-getopt\n"
                 "If BibTeXConv-ODT is not required, it can be disabled by setting WITH_BIBTEXCONV_ODT=OFF (add -DWITH_BIBTEXCONV_ODT=OFF to CMake options)!")
      ENDIF()

      # ====== ZIP (required by bibtexconv-odt) =============================
      FIND_PROGRAM(ZIP zip PATHS ${TOOL_SEARCH_PATHS})
      IF (ZIP)
         EXECUTE_PROCESS(COMMAND "${ZIP}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE ZIP_OUTPUT
                         ERROR_VARIABLE ZIP_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         SET(ZIP_VERSION "")
         IF (ZIP_OUTPUT MATCHES "Zip ([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)")
            SET(ZIP_VERSION "${CMAKE_MATCH_1}")
         ELSE()
            STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" ZIP_VERSION "${ZIP_OUTPUT}")
         ENDIF()
         IF (NOT ZIP_VERSION)
            SET(ZIP_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "ZIP found: ${ZIP} (version ${ZIP_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find ZIP! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y zip\n"
                 " * Fedora:        sudo dnf install -y zip\n"
                 " * OpenSUSE:      sudo zypper install -y zip\n"
                 " * Alpine:        sudo apk add zip\n"
                 " * FreeBSD:       sudo pkg install -y zip\n"
                 " * NetBSD:        sudo pkgin -y install zip\n"
                 " * OpenBSD:       sudo pkg_add zip\n"
                 " * Solaris:       sudo pkg install compress/zip\n"
                 " * Apple:         brew install zip\n"
                 "If BibTeXConv-ODT is not required, it can be disabled by setting WITH_BIBTEXCONV_ODT=OFF (add -DWITH_BIBTEXCONV_ODT=OFF to CMake options)!")
      ENDIF()
   ENDIF()

   # ====== Python 3 (required by ietf2bibtex and bibtexconv tests) =========
   IF (WITH_BIBTEXCONV OR WITH_IETF2BIBTEX)
      FIND_PROGRAM(PYTHON3 python3 PATHS ${TOOL_SEARCH_PATHS})
      IF (PYTHON3)
         EXECUTE_PROCESS(COMMAND "${PYTHON3}" --version
                         INPUT_FILE /dev/null
                         OUTPUT_VARIABLE PYTHON3_OUTPUT
                         ERROR_VARIABLE PYTHON3_OUTPUT
                         TIMEOUT 5
                         OUTPUT_STRIP_TRAILING_WHITESPACE)
         STRING(REGEX MATCH "([0-9]+\\.[0-9]+\\.[0-9]+|[0-9]+\\.[0-9]+)" PYTHON3_VERSION "${PYTHON3_OUTPUT}")
         IF (NOT PYTHON3_VERSION)
            SET(PYTHON3_VERSION "unknown")
         ENDIF()
         MESSAGE(STATUS "Python found: ${PYTHON3} (version ${PYTHON3_VERSION})")
      ELSE()
         MESSAGE(FATAL_ERROR "Cannot find Python! Try:\n"
                 " * Ubuntu/Debian: sudo apt install -y python3\n"
                 " * Fedora:        sudo dnf install -y python3\n"
                 " * OpenSUSE:      sudo zypper install -y python3\n"
                 " * Alpine:        sudo apk add python3\n"
                 " * FreeBSD:       sudo pkg install -y python3\n"
                 " * NetBSD:        sudo pkgin -y install python312\n"
                 " * OpenBSD:       sudo pkg_add python3\n"
                 " * Solaris:       sudo pkg install runtime/python-39\n"
                 " * Apple:         brew install python")
      ENDIF()
   ENDIF()
ENDIF()


#############################################################################
#### SUBDIRECTORIES                                                      ####
#############################################################################

ADD_SUBDIRECTORY(src)
