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


#############################################################################
#### TEST REQUIREMENTS                                                   ####
#############################################################################

# ====== xmllint ============================================================
FIND_PROGRAM(XMLLINT xmllint)
IF (NOT XMLLINT)
   MESSAGE(FATAL_ERROR "Cannot find xmllint! Try:\n"
           " * Ubuntu/Debian: sudo apt install -y libxml2-utils\n"
           " * Fedora:        sudo dnf install -y libxml2\n"
           " * SuSE:          sudo zypper install -y libxml2-tools\n"
           " * Alpine:        sudo apk add libxml2-utils\n"
           " * FreeBSD:       sudo pkg install -y libxml2\n"
           " * NetBSD:        sudo pkgin -y install libxml2\n"
           " * OpenBSD:       sudo pkg_add libxml\n"
           " * Solaris:       sudo pkg install library/libxml2\n"
           " * Apple:         brew install libxml2")
ENDIF()

# ====== zip (required by bibtexconv-odt) ===================================
FIND_PROGRAM(ZIP zip)
IF (NOT ZIP)
   MESSAGE(FATAL_ERROR "Cannot find zip! Try:\n"
           " * Ubuntu/Debian: sudo apt install -y zip\n"
           " * Fedora:        sudo dnf install -y zip\n"
           " * SuSE:          sudo zypper install -y zip\n"
           " * Alpine:        sudo apk add zip\n"
           " * FreeBSD:       sudo pkg install -y zip\n"
           " * NetBSD:        sudo pkgin -y install zip\n"
           " * OpenBSD:       sudo pkg_add zip\n"
           " * Solaris:       sudo pkg install compress/zip\n"
           " * Apple:         brew install zip")
ENDIF()

# ====== Python 3 (required by ietf2bibtex) =================================
FIND_PROGRAM(PYTHON3 python3)
IF (NOT PYTHON3)
   MESSAGE(FATAL_ERROR "Cannot find python3! Try:\n"
           " * Ubuntu/Debian: sudo apt install -y python3\n"
           " * Fedora:        sudo dnf install -y python3\n"
           " * SuSE:          sudo zypper install -y python3\n"
           " * Alpine:        sudo apk add python3\n"
           " * FreeBSD:       sudo pkg install -y python3\n"
           " * NetBSD:        sudo pkgin -y install python312\n"
           " * OpenBSD:       sudo pkg_add python3\n"
           " * Solaris:       sudo pkg install runtime/python-39\n"
           " * Apple:         brew install python")
ENDIF()


#############################################################################
#### STAGING & DIRECTORIES                                               ####
#############################################################################

SET(EXAMPLES_DIR    "${CMAKE_SOURCE_DIR}/src")
SET(TESTDATA_DIR    "${CMAKE_CURRENT_SOURCE_DIR}/testdata")
SET(TEST_BIN_DIR    "${CMAKE_CURRENT_BINARY_DIR}/bin")
SET(TEST_CONFIG_DIR "${CMAKE_CURRENT_BINARY_DIR}/configs")
SET(TEST_WORK_ROOT  "${CMAKE_CURRENT_BINARY_DIR}/work")

FILE(MAKE_DIRECTORY "${TEST_BIN_DIR}" "${TEST_CONFIG_DIR}" "${TEST_WORK_ROOT}")

# Stage uninstalled scripts with their installed names and +x permissions:
FILE(REMOVE
   "${TEST_BIN_DIR}/bibtexconv-odt"
   "${TEST_BIN_DIR}/ietf2bibtex"
   "${TEST_BIN_DIR}/get-author-url"
)
FILE(COPY
   "${CMAKE_BINARY_DIR}/src/bibtexconv-odt.versioned"
   "${CMAKE_BINARY_DIR}/src/ietf2bibtex.versioned"
   "${EXAMPLES_DIR}/get-author-url"
   DESTINATION "${TEST_BIN_DIR}"
   FILE_PERMISSIONS OWNER_READ OWNER_WRITE OWNER_EXECUTE
                    GROUP_READ GROUP_EXECUTE
                    WORLD_READ WORLD_EXECUTE
)
FILE(RENAME "${TEST_BIN_DIR}/bibtexconv-odt.versioned" "${TEST_BIN_DIR}/bibtexconv-odt")
FILE(RENAME "${TEST_BIN_DIR}/ietf2bibtex.versioned"    "${TEST_BIN_DIR}/ietf2bibtex")


#############################################################################
#### TEST REGISTRATION HELPER                                            ####
#############################################################################

FUNCTION(SERIALIZE_LIST OUT_VAR VAR_NAME)
   SET(CONTENT "SET(${VAR_NAME})\n")
   FOREACH(ITEM IN LISTS ARGN)
      STRING(APPEND CONTENT "LIST(APPEND ${VAR_NAME} [===[${ITEM}]===])\n")
   ENDFOREACH()
   SET(${OUT_VAR} "${CONTENT}" PARENT_SCOPE)
ENDFUNCTION()

FUNCTION(ADD_CLI_TEST)
   SET(OPTIONS "")
   SET(ONE_VALUE_ARGS
      NAME
      TIMEOUT
      RESOURCE_LOCK
      INPUT_FILE
      OUTPUT_FILE
      EXPECTED_EXIT
      INPUT_FILE_2
      OUTPUT_FILE_2
      EXPECTED_EXIT_2
      INPUT_FILE_3
      OUTPUT_FILE_3
      EXPECTED_EXIT_3
      PAYLOAD_FILE
      PAYLOAD_CONTENT
   )
   SET(MULTI_VALUE_ARGS
      LABELS
      MAKE_DIRS
      STAGE_FILES
      CONFIGURE_FILES
      RENAME_FILES
      CONCAT_FILES
      COMMAND
      COMMAND_2
      COMMAND_3
      OUTPUT_REGEX
      OUTPUT_NOT_REGEX
      STDOUT_REGEX
      STDOUT_NOT_REGEX
      STDERR_REGEX
      STDERR_NOT_REGEX
      EXPECTED_FILES
      FORBIDDEN_FILES
      COMPARE_FILES
      COMPARE_BIB_FILES
      UNPACK_ZIPS
      XMLLINT_FILES
      XPATH_CHECKS
      XPATH_NOT_CHECKS
      FILE_REGEX_CHECKS
      FILE_NOT_REGEX_CHECKS
   )
   CMAKE_PARSE_ARGUMENTS(ARG "${OPTIONS}" "${ONE_VALUE_ARGS}" "${MULTI_VALUE_ARGS}" ${ARGN})

   IF (NOT ARG_NAME)
      MESSAGE(FATAL_ERROR "ADD_CLI_TEST called without NAME!")
   ENDIF()
   IF (ARG_UNPARSED_ARGUMENTS)
      MESSAGE(FATAL_ERROR "ADD_CLI_TEST(${ARG_NAME}): Unknown arguments: ${ARG_UNPARSED_ARGUMENTS}")
   ENDIF()
   IF (NOT ARG_EXPECTED_EXIT)
      SET(ARG_EXPECTED_EXIT "0")
   ENDIF()
   IF (NOT ARG_EXPECTED_EXIT_2)
      SET(ARG_EXPECTED_EXIT_2 "0")
   ENDIF()
   IF (NOT ARG_EXPECTED_EXIT_3)
      SET(ARG_EXPECTED_EXIT_3 "0")
   ENDIF()

   IF (NOT ARG_TIMEOUT)
      LIST(FIND ARG_LABELS "network" IS_NETWORK_INDEX)
      IF (IS_NETWORK_INDEX GREATER -1)
         SET(ARG_TIMEOUT 120)
      ELSE()
         SET(ARG_TIMEOUT 30)
      ENDIF()
   ENDIF()

   SET(CONFIG_FILE "${TEST_CONFIG_DIR}/${ARG_NAME}.cmake")
   SET(CFG "# Auto-generated CTest configuration for ${ARG_NAME}\n")
   STRING(APPEND CFG "SET(TEST_NAME       [===[${ARG_NAME}]===])\n")
   STRING(APPEND CFG "SET(WORK_DIR        [===[${TEST_WORK_ROOT}/${ARG_NAME}]===])\n")
   STRING(APPEND CFG "SET(TEST_BIN_DIR    [===[${TEST_BIN_DIR}]===])\n")
   STRING(APPEND CFG "SET(XMLLINT         [===[${XMLLINT}]===])\n")
   STRING(APPEND CFG "SET(INPUT_FILE      [===[${ARG_INPUT_FILE}]===])\n")
   STRING(APPEND CFG "SET(OUTPUT_FILE     [===[${ARG_OUTPUT_FILE}]===])\n")
   STRING(APPEND CFG "SET(EXPECTED_EXIT   [===[${ARG_EXPECTED_EXIT}]===])\n")
   STRING(APPEND CFG "SET(INPUT_FILE_2    [===[${ARG_INPUT_FILE_2}]===])\n")
   STRING(APPEND CFG "SET(OUTPUT_FILE_2   [===[${ARG_OUTPUT_FILE_2}]===])\n")
   STRING(APPEND CFG "SET(EXPECTED_EXIT_2 [===[${ARG_EXPECTED_EXIT_2}]===])\n")
   STRING(APPEND CFG "SET(INPUT_FILE_3    [===[${ARG_INPUT_FILE_3}]===])\n")
   STRING(APPEND CFG "SET(OUTPUT_FILE_3   [===[${ARG_OUTPUT_FILE_3}]===])\n")
   STRING(APPEND CFG "SET(EXPECTED_EXIT_3 [===[${ARG_EXPECTED_EXIT_3}]===])\n")
   STRING(APPEND CFG "SET(PAYLOAD_FILE    [===[${ARG_PAYLOAD_FILE}]===])\n")
   STRING(APPEND CFG "SET(PAYLOAD_CONTENT [===[${ARG_PAYLOAD_CONTENT}]===])\n")

   FOREACH(LIST_KEY
           MAKE_DIRS
           STAGE_FILES
           CONFIGURE_FILES
           RENAME_FILES
           CONCAT_FILES
           COMMAND
           COMMAND_2
           COMMAND_3
           OUTPUT_REGEX
           OUTPUT_NOT_REGEX
           STDOUT_REGEX
           STDOUT_NOT_REGEX
           STDERR_REGEX
           STDERR_NOT_REGEX
           EXPECTED_FILES
           FORBIDDEN_FILES
           COMPARE_FILES
           COMPARE_BIB_FILES
           UNPACK_ZIPS
           XMLLINT_FILES
           XPATH_CHECKS
           XPATH_NOT_CHECKS
           FILE_REGEX_CHECKS
           FILE_NOT_REGEX_CHECKS)
      SERIALIZE_LIST(LIST_BLOCK "${LIST_KEY}" ${ARG_${LIST_KEY}})
      STRING(APPEND CFG "${LIST_BLOCK}")
   ENDFOREACH()

   FILE(GENERATE OUTPUT "${CONFIG_FILE}" CONTENT "${CFG}")

   ADD_TEST(
      NAME "${ARG_NAME}"
      COMMAND "${CMAKE_COMMAND}"
         "-DTEST_CONFIG=${CONFIG_FILE}"
         "-DBIBTEXCONV_BIN=$<TARGET_FILE:bibtexconv>"
         "-DBIBTEXCONV_DIR=$<TARGET_FILE_DIR:bibtexconv>"
         -P "${CMAKE_CURRENT_SOURCE_DIR}/run-test.cmake"
   )

   SET_TESTS_PROPERTIES("${ARG_NAME}" PROPERTIES
      TIMEOUT "${ARG_TIMEOUT}"
      SKIP_RETURN_CODE 77
   )
   IF (ARG_LABELS)
      SET_TESTS_PROPERTIES("${ARG_NAME}" PROPERTIES LABELS "${ARG_LABELS}")
   ENDIF()
   IF (ARG_RESOURCE_LOCK)
      SET_TESTS_PROPERTIES("${ARG_NAME}" PROPERTIES RESOURCE_LOCK "${ARG_RESOURCE_LOCK}")
   ENDIF()
ENDFUNCTION()


#############################################################################
#### PER-PROGRAM TEST SUITES                                             ####
#############################################################################

INCLUDE("${CMAKE_CURRENT_SOURCE_DIR}/tests-bibtexconv.cmake")
INCLUDE("${CMAKE_CURRENT_SOURCE_DIR}/tests-bibtexconv-odt.cmake")
INCLUDE("${CMAKE_CURRENT_SOURCE_DIR}/tests-ietf2bibtex.cmake")
