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
# Copyright (C) 2010-2027 by Thomas Dreibholz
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

IF (NOT DEFINED TEST_CONFIG OR NOT EXISTS "${TEST_CONFIG}")
   MESSAGE(FATAL_ERROR "TEST_CONFIG is missing or does not exist: '${TEST_CONFIG}'")
ENDIF()
IF (NOT DEFINED BIBTEXCONV_DIR)
   MESSAGE(FATAL_ERROR "BIBTEXCONV_DIR is not defined!")
ENDIF()
IF (DEFINED BIBTEXCONV_BIN AND NOT "${BIBTEXCONV_BIN}" STREQUAL "")
   IF (NOT EXISTS "${BIBTEXCONV_BIN}")
      MESSAGE(FATAL_ERROR
         "bibtexconv binary not found at '${BIBTEXCONV_BIN}'! "
         "Build the project first (e.g. 'cmake --build .') before running ctest.")
   ENDIF()
ENDIF()

INCLUDE("${TEST_CONFIG}")

# Substitution helpers for @SEMICOLON@, @NBSP@, and @ODT_NBSP@ in regexes:
SET(AMP       "&")
SET(SEMICOLON ";")
SET(NBSP      "${AMP}nbsp${SEMICOLON}")
STRING(ASCII 194 160 ODT_NBSP)

# ====== Helper functions ===================================================
FUNCTION(RESOLVE_WORK_PATH OUT_VAR PATH_VAL)
   IF ("${PATH_VAL}" STREQUAL "")
      SET(${OUT_VAR} "" PARENT_SCOPE)
   ELSEIF (IS_ABSOLUTE "${PATH_VAL}")
      SET(${OUT_VAR} "${PATH_VAL}" PARENT_SCOPE)
   ELSE()
      SET(${OUT_VAR} "${WORK_DIR}/${PATH_VAL}" PARENT_SCOPE)
   ENDIF()
ENDFUNCTION()

FUNCTION(ASSERT_EVEN_LIST LIST_NAME LIST_LEN)
   MATH(EXPR REM "${LIST_LEN} % 2")
   IF (NOT REM EQUAL 0)
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] ${LIST_NAME} has odd length (${LIST_LEN}); "
         "expected pairs (use @SEMICOLON@ instead of ';' inside patterns)!")
   ENDIF()
ENDFUNCTION()

# ====== Prepare isolated working directory =================================
FILE(REMOVE_RECURSE "${WORK_DIR}")
FILE(MAKE_DIRECTORY "${WORK_DIR}" "${WORK_DIR}/tmp")

FOREACH(SUBDIR IN LISTS MAKE_DIRS)
   FILE(MAKE_DIRECTORY "${WORK_DIR}/${SUBDIR}")
ENDFOREACH()

SET(TEST_PATH "${TEST_BIN_DIR}")
IF (NOT "${BIBTEXCONV_DIR}" STREQUAL "" AND NOT "${BIBTEXCONV_DIR}" STREQUAL "${TEST_BIN_DIR}")
   SET(TEST_PATH "${TEST_PATH}:${BIBTEXCONV_DIR}")
ENDIF()
SET(ENV{PATH}        "${TEST_PATH}:${WORK_DIR}:$ENV{PATH}")
SET(ENV{TMPDIR}      "${WORK_DIR}/tmp")
SET(ENV{LC_MESSAGES} "C")
SET(ENV{NO_PROXY}    "127.0.0.1,localhost")
SET(ENV{no_proxy}    "127.0.0.1,localhost")

STRING(REPLACE " " "%20" WORK_DIR_URL "${WORK_DIR}")

# ====== Optional local payload file for offline URL tests ==================
SET(PAYLOAD_MD5       "")
SET(PAYLOAD_MD5_UPPER "")
IF (NOT "${PAYLOAD_FILE}" STREQUAL "")
   GET_FILENAME_COMPONENT(PAYLOAD_DIR "${WORK_DIR}/${PAYLOAD_FILE}" DIRECTORY)
   FILE(MAKE_DIRECTORY "${PAYLOAD_DIR}")
   FILE(WRITE "${WORK_DIR}/${PAYLOAD_FILE}" "${PAYLOAD_CONTENT}")
   FILE(MD5 "${WORK_DIR}/${PAYLOAD_FILE}" PAYLOAD_MD5)
   STRING(TOUPPER "${PAYLOAD_MD5}" PAYLOAD_MD5_UPPER)
ENDIF()

# ====== Optional inline files written directly into WORK_DIR ===============
LIST(LENGTH WRITE_FILES WRITE_LEN)
IF (WRITE_LEN GREATER 0)
   ASSERT_EVEN_LIST("WRITE_FILES" "${WRITE_LEN}")
   MATH(EXPR WRITE_LAST "${WRITE_LEN} - 1")
   FOREACH(IDX RANGE 0 ${WRITE_LAST} 2)
      MATH(EXPR CONTENT_IDX "${IDX} + 1")
      LIST(GET WRITE_FILES ${IDX}         DEST_REL)
      LIST(GET WRITE_FILES ${CONTENT_IDX} DEST_CONTENT)
      STRING(REPLACE "@SEMICOLON@"    ";"               DEST_CONTENT "${DEST_CONTENT}")
      STRING(REPLACE "@EMPTY@"        ""                DEST_CONTENT "${DEST_CONTENT}")
      STRING(REPLACE "@WORK_DIR@"     "${WORK_DIR}"     DEST_CONTENT "${DEST_CONTENT}")
      STRING(REPLACE "@WORK_DIR_URL@" "${WORK_DIR_URL}" DEST_CONTENT "${DEST_CONTENT}")
      RESOLVE_WORK_PATH(DEST_FILE "${DEST_REL}")
      GET_FILENAME_COMPONENT(DEST_DIR "${DEST_FILE}" DIRECTORY)
      IF (NOT "${DEST_DIR}" STREQUAL "")
         FILE(MAKE_DIRECTORY "${DEST_DIR}")
      ENDIF()
      FILE(WRITE "${DEST_FILE}" "${DEST_CONTENT}")
   ENDFOREACH()
ENDIF()

# ====== Stage, configure, rename & concatenate input fixtures ==============
FOREACH(SRC_FILE IN LISTS STAGE_FILES)
   IF (NOT EXISTS "${SRC_FILE}")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] Missing staged file:${SRC_FILE}")
   ENDIF()
   FILE(COPY "${SRC_FILE}" DESTINATION "${WORK_DIR}")
ENDFOREACH()

FOREACH(SRC_TEMPLATE IN LISTS CONFIGURE_FILES)
   IF (NOT EXISTS "${SRC_TEMPLATE}")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] Missing template file:${SRC_TEMPLATE}")
   ENDIF()
   GET_FILENAME_COMPONENT(TPL_NAME "${SRC_TEMPLATE}" NAME)
   STRING(REGEX REPLACE "\\.in$" "" OUT_NAME "${TPL_NAME}")
   CONFIGURE_FILE("${SRC_TEMPLATE}" "${WORK_DIR}/${OUT_NAME}" @ONLY)
ENDFOREACH()

LIST(LENGTH RENAME_FILES RENAME_LEN)
IF (RENAME_LEN GREATER 0)
   ASSERT_EVEN_LIST("RENAME_FILES" "${RENAME_LEN}")
   MATH(EXPR RENAME_LAST "${RENAME_LEN} - 1")
   FOREACH(IDX RANGE 0 ${RENAME_LAST} 2)
      MATH(EXPR DST_IDX "${IDX} + 1")
      LIST(GET RENAME_FILES ${IDX}     SRC_REL)
      LIST(GET RENAME_FILES ${DST_IDX} DST_REL)
      IF (NOT EXISTS "${WORK_DIR}/${SRC_REL}")
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] File to rename does not exist: ${WORK_DIR}/${SRC_REL}")
      ENDIF()
      FILE(RENAME "${WORK_DIR}/${SRC_REL}" "${WORK_DIR}/${DST_REL}")
   ENDFOREACH()
ENDIF()

LIST(LENGTH CONCAT_FILES CONCAT_LEN)
IF (CONCAT_LEN GREATER 0)
   MATH(EXPR CONCAT_REM "${CONCAT_LEN} % 3")
   IF (NOT CONCAT_REM EQUAL 0)
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] CONCAT_FILES expects triples: <dest> <src1> <src2>!")
   ENDIF()
   MATH(EXPR CONCAT_LAST "${CONCAT_LEN} - 1")
   FOREACH(IDX RANGE 0 ${CONCAT_LAST} 3)
      MATH(EXPR SRC1_IDX "${IDX} + 1")
      MATH(EXPR SRC2_IDX "${IDX} + 2")
      LIST(GET CONCAT_FILES ${IDX}      DEST_REL)
      LIST(GET CONCAT_FILES ${SRC1_IDX} SRC1_REL)
      LIST(GET CONCAT_FILES ${SRC2_IDX} SRC2_REL)
      RESOLVE_WORK_PATH(DEST_FILE "${DEST_REL}")
      RESOLVE_WORK_PATH(SRC1_FILE "${SRC1_REL}")
      RESOLVE_WORK_PATH(SRC2_FILE "${SRC2_REL}")
      FILE(READ "${SRC1_FILE}" PART1)
      FILE(READ "${SRC2_FILE}" PART2)
      FILE(WRITE "${DEST_FILE}" "${PART1}\n${PART2}\n")
   ENDFOREACH()
ENDIF()

# ====== Command execution helper ===========================================
SET(TEST_SKIPPED FALSE)

FUNCTION(RUN_COMMAND_STEP STEP_LABEL CMD_VAR IN_FILE OUT_FILE EXP_EXIT OUT_STDOUT OUT_STDERR)
   RESOLVE_WORK_PATH(RESOLVED_IN  "${IN_FILE}")
   RESOLVE_WORK_PATH(RESOLVED_OUT "${OUT_FILE}")

   SET(EXEC_ARGS
      COMMAND ${${CMD_VAR}}
      WORKING_DIRECTORY "${WORK_DIR}"
      RESULT_VARIABLE STEP_RES
      ERROR_VARIABLE  STEP_ERR
   )
   IF (NOT "${RESOLVED_IN}" STREQUAL "")
      LIST(APPEND EXEC_ARGS INPUT_FILE "${RESOLVED_IN}")
   ENDIF()
   IF (NOT "${RESOLVED_OUT}" STREQUAL "")
      GET_FILENAME_COMPONENT(OUT_PARENT "${RESOLVED_OUT}" DIRECTORY)
      IF (NOT "${OUT_PARENT}" STREQUAL "")
         FILE(MAKE_DIRECTORY "${OUT_PARENT}")
      ENDIF()
      LIST(APPEND EXEC_ARGS OUTPUT_FILE "${RESOLVED_OUT}")
   ELSE()
      LIST(APPEND EXEC_ARGS OUTPUT_VARIABLE STEP_OUT)
   ENDIF()

   MESSAGE(STATUS "[${TEST_NAME}]${STEP_LABEL}: ${${CMD_VAR}}")
   EXECUTE_PROCESS(${EXEC_ARGS})

   # Reject signal deaths (e.g. "Segmentation fault") even when NONZERO is expected:
   IF (NOT "${STEP_RES}" MATCHES "^-?[0-9]+$")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] ${STEP_LABEL} terminated abnormally (${STEP_RES})!\n"
         "STDERR:\n${STEP_ERR}")
   ENDIF()

   # Respect helper skip signal (exit 77):
   IF (STEP_RES EQUAL 77)
      MESSAGE(STATUS "[${TEST_NAME}] ${STEP_LABEL} skipped (exit 77):${STEP_ERR}")
      SET(TEST_SKIPPED TRUE PARENT_SCOPE)
      RETURN()
   ENDIF()

   IF ("${EXP_EXIT}" STREQUAL "NONZERO")
      IF (STEP_RES EQUAL 0)
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}]${STEP_LABEL} exited with 0, expected non-zero!\n"
            "STDOUT:\n${STEP_OUT}\nSTDERR:\n${STEP_ERR}")
      ENDIF()
   ELSE()
      IF (NOT STEP_RES EQUAL EXP_EXIT)
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}]${STEP_LABEL} exited with ${STEP_RES}, expected${EXP_EXIT}!\n"
            "STDOUT:\n${STEP_OUT}\nSTDERR:\n${STEP_ERR}")
      ENDIF()
   ENDIF()

   SET(${OUT_STDOUT} "${STEP_OUT}" PARENT_SCOPE)
   SET(${OUT_STDERR} "${STEP_ERR}" PARENT_SCOPE)
ENDFUNCTION()

# Prepare offline-safe XML copy when external DTDs are declared without local catalogs:
SET(E "&#")
STRING(CONCAT XHTML_ENTITY_SUBSET
   "[\n"
   "  <!ENTITY nbsp \"${E}160;\">\n"
   "  <!ENTITY iexcl \"${E}161;\">\n"
   "  <!ENTITY cent \"${E}162;\">\n"
   "  <!ENTITY pound \"${E}163;\">\n"
   "  <!ENTITY curren \"${E}164;\">\n"
   "  <!ENTITY yen \"${E}165;\">\n"
   "  <!ENTITY brvbar \"${E}166;\">\n"
   "  <!ENTITY sect \"${E}167;\">\n"
   "  <!ENTITY uml \"${E}168;\">\n"
   "  <!ENTITY copy \"${E}169;\">\n"
   "  <!ENTITY ordf \"${E}170;\">\n"
   "  <!ENTITY laquo \"${E}171;\">\n"
   "  <!ENTITY not \"${E}172;\">\n"
   "  <!ENTITY shy \"${E}173;\">\n"
   "  <!ENTITY reg \"${E}174;\">\n"
   "  <!ENTITY macr \"${E}175;\">\n"
   "  <!ENTITY deg \"${E}176;\">\n"
   "  <!ENTITY plusmn \"${E}177;\">\n"
   "  <!ENTITY sup2 \"${E}178;\">\n"
   "  <!ENTITY sup3 \"${E}179;\">\n"
   "  <!ENTITY acute \"${E}180;\">\n"
   "  <!ENTITY micro \"${E}181;\">\n"
   "  <!ENTITY para \"${E}182;\">\n"
   "  <!ENTITY middot \"${E}183;\">\n"
   "  <!ENTITY cedil \"${E}184;\">\n"
   "  <!ENTITY sup1 \"${E}185;\">\n"
   "  <!ENTITY ordm \"${E}186;\">\n"
   "  <!ENTITY raquo \"${E}187;\">\n"
   "  <!ENTITY frac14 \"${E}188;\">\n"
   "  <!ENTITY frac12 \"${E}189;\">\n"
   "  <!ENTITY frac34 \"${E}190;\">\n"
   "  <!ENTITY iquest \"${E}191;\">\n"
   "  <!ENTITY Agrave \"${E}192;\">\n"
   "  <!ENTITY Aacute \"${E}193;\">\n"
   "  <!ENTITY Acirc \"${E}194;\">\n"
   "  <!ENTITY Atilde \"${E}195;\">\n"
   "  <!ENTITY Auml \"${E}196;\">\n"
   "  <!ENTITY Aring \"${E}197;\">\n"
   "  <!ENTITY AElig \"${E}198;\">\n"
   "  <!ENTITY Ccedil \"${E}199;\">\n"
   "  <!ENTITY Egrave \"${E}200;\">\n"
   "  <!ENTITY Eacute \"${E}201;\">\n"
   "  <!ENTITY Ecirc \"${E}202;\">\n"
   "  <!ENTITY Euml \"${E}203;\">\n"
   "  <!ENTITY Igrave \"${E}204;\">\n"
   "  <!ENTITY Iacute \"${E}205;\">\n"
   "  <!ENTITY Icirc \"${E}206;\">\n"
   "  <!ENTITY Iuml \"${E}207;\">\n"
   "  <!ENTITY ETH \"${E}208;\">\n"
   "  <!ENTITY Ntilde \"${E}209;\">\n"
   "  <!ENTITY Ograve \"${E}210;\">\n"
   "  <!ENTITY Oacute \"${E}211;\">\n"
   "  <!ENTITY Ocirc \"${E}212;\">\n"
   "  <!ENTITY Otilde \"${E}213;\">\n"
   "  <!ENTITY Ouml \"${E}214;\">\n"
   "  <!ENTITY times \"${E}215;\">\n"
   "  <!ENTITY Oslash \"${E}216;\">\n"
   "  <!ENTITY Ugrave \"${E}217;\">\n"
   "  <!ENTITY Uacute \"${E}218;\">\n"
   "  <!ENTITY Ucirc \"${E}219;\">\n"
   "  <!ENTITY Uuml \"${E}220;\">\n"
   "  <!ENTITY Yacute \"${E}221;\">\n"
   "  <!ENTITY THORN \"${E}222;\">\n"
   "  <!ENTITY szlig \"${E}223;\">\n"
   "  <!ENTITY agrave \"${E}224;\">\n"
   "  <!ENTITY aacute \"${E}225;\">\n"
   "  <!ENTITY acirc \"${E}226;\">\n"
   "  <!ENTITY atilde \"${E}227;\">\n"
   "  <!ENTITY auml \"${E}228;\">\n"
   "  <!ENTITY aring \"${E}229;\">\n"
   "  <!ENTITY aelig \"${E}230;\">\n"
   "  <!ENTITY ccedil \"${E}231;\">\n"
   "  <!ENTITY egrave \"${E}232;\">\n"
   "  <!ENTITY eacute \"${E}233;\">\n"
   "  <!ENTITY ecirc \"${E}234;\">\n"
   "  <!ENTITY euml \"${E}235;\">\n"
   "  <!ENTITY igrave \"${E}236;\">\n"
   "  <!ENTITY iacute \"${E}237;\">\n"
   "  <!ENTITY icirc \"${E}238;\">\n"
   "  <!ENTITY iuml \"${E}239;\">\n"
   "  <!ENTITY eth \"${E}240;\">\n"
   "  <!ENTITY ntilde \"${E}241;\">\n"
   "  <!ENTITY ograve \"${E}242;\">\n"
   "  <!ENTITY oacute \"${E}243;\">\n"
   "  <!ENTITY ocirc \"${E}244;\">\n"
   "  <!ENTITY otilde \"${E}245;\">\n"
   "  <!ENTITY ouml \"${E}246;\">\n"
   "  <!ENTITY divide \"${E}247;\">\n"
   "  <!ENTITY oslash \"${E}248;\">\n"
   "  <!ENTITY ugrave \"${E}249;\">\n"
   "  <!ENTITY uacute \"${E}250;\">\n"
   "  <!ENTITY ucirc \"${E}251;\">\n"
   "  <!ENTITY uuml \"${E}252;\">\n"
   "  <!ENTITY yacute \"${E}253;\">\n"
   "  <!ENTITY thorn \"${E}254;\">\n"
   "  <!ENTITY yuml \"${E}255;\">\n"
   "  <!ENTITY OElig \"${E}338;\">\n"
   "  <!ENTITY oelig \"${E}339;\">\n"
   "  <!ENTITY Scaron \"${E}352;\">\n"
   "  <!ENTITY scaron \"${E}353;\">\n"
   "  <!ENTITY Yuml \"${E}376;\">\n"
   "  <!ENTITY ndash \"${E}8211;\">\n"
   "  <!ENTITY mdash \"${E}8212;\">\n"
   "  <!ENTITY lsquo \"${E}8216;\">\n"
   "  <!ENTITY rsquo \"${E}8217;\">\n"
   "  <!ENTITY sbquo \"${E}8218;\">\n"
   "  <!ENTITY ldquo \"${E}8220;\">\n"
   "  <!ENTITY rdquo \"${E}8221;\">\n"
   "  <!ENTITY bdquo \"${E}8222;\">\n"
   "  <!ENTITY dagger \"${E}8224;\">\n"
   "  <!ENTITY Dagger \"${E}8225;\">\n"
   "  <!ENTITY bull \"${E}8226;\">\n"
   "  <!ENTITY hellip \"${E}8230;\">\n"
   "  <!ENTITY permil \"${E}8240;\">\n"
   "  <!ENTITY lsaquo \"${E}8249;\">\n"
   "  <!ENTITY rsaquo \"${E}8250;\">\n"
   "  <!ENTITY euro \"${E}8364;\">\n"
   "  <!ENTITY trade \"${E}8482;\">\n"
   "]")

FUNCTION(PREPARE_OFFLINE_XML OUT_XML_PATH SRC_XML_PATH)
   FILE(READ "${SRC_XML_PATH}" XML_CONTENT)
   IF ("${XML_CONTENT}" MATCHES "<!DOCTYPE[ \t\r\n]+[A-Za-z0-9_:-]+[ \t\r\n]+(PUBLIC|SYSTEM)")
      # Case 1: External DTD with an existing internal subset "[ ... ]"
      STRING(REGEX REPLACE
         "(<!DOCTYPE[ \t\r\n]+[A-Za-z0-9_:-]+)[ \t\r\n]+(PUBLIC[ \t\r\n]+\"[^\"]*\"[ \t\r\n]+\"[^\"]*\"|SYSTEM[ \t\r\n]+\"[^\"]*\")[ \t\r\n]*\\["
         "\\1 ["
         XML_CONTENT "${XML_CONTENT}")
      # Case 2: External DTD without an internal subset
      STRING(REGEX REPLACE
         "(<!DOCTYPE[ \t\r\n]+[A-Za-z0-9_:-]+)[ \t\r\n]+(PUBLIC|SYSTEM)[^>\\[]*>"
         "\\1 ${XHTML_ENTITY_SUBSET}>"
         XML_CONTENT "${XML_CONTENT}")
      STRING(MD5 PATH_HASH "${SRC_XML_PATH}")
      SET(SANITIZED_PATH "${WORK_DIR}/tmp/xmllint-${PATH_HASH}.xml")
      FILE(WRITE "${SANITIZED_PATH}" "${XML_CONTENT}")
      SET(${OUT_XML_PATH} "${SANITIZED_PATH}" PARENT_SCOPE)
   ELSE()
      SET(${OUT_XML_PATH} "${SRC_XML_PATH}" PARENT_SCOPE)
   ENDIF()
ENDFUNCTION()

# ====== Execute command step(s) ============================================
SET(ALL_STDOUT "")
SET(ALL_STDERR "")

IF (COMMAND)
   RUN_COMMAND_STEP("Step 1" COMMAND "${INPUT_FILE}" "${OUTPUT_FILE}" "${EXPECTED_EXIT}" OUT1 ERR1)
   STRING(APPEND ALL_STDOUT "${OUT1}")
   STRING(APPEND ALL_STDERR "${ERR1}")
ENDIF()

IF (TEST_SKIPPED)
   RETURN()
ENDIF()

IF (COMMAND_2)
   RUN_COMMAND_STEP("Step 2" COMMAND_2 "${INPUT_FILE_2}" "${OUTPUT_FILE_2}" "${EXPECTED_EXIT_2}" OUT2 ERR2)
   STRING(APPEND ALL_STDOUT "${OUT2}")
   STRING(APPEND ALL_STDERR "${ERR2}")
ENDIF()

IF (TEST_SKIPPED)
   RETURN()
ENDIF()

IF (COMMAND_3)
   RUN_COMMAND_STEP("Step 3" COMMAND_3 "${INPUT_FILE_3}" "${OUTPUT_FILE_3}" "${EXPECTED_EXIT_3}" OUT3 ERR3)
   STRING(APPEND ALL_STDOUT "${OUT3}")
   STRING(APPEND ALL_STDERR "${ERR3}")
ENDIF()

IF (TEST_SKIPPED)
   RETURN()
ENDIF()

SET(ALL_OUTPUT "${ALL_STDOUT}\n${ALL_STDERR}")

# ====== Check combined / stdout / stderr regular expressions ===============
FOREACH(RX IN LISTS OUTPUT_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF (NOT "${ALL_OUTPUT}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] Output did not match regex '${RX_EXPANDED}'!\n"
         "STDOUT:\n${ALL_STDOUT}\nSTDERR:\n${ALL_STDERR}")
   ENDIF()
ENDFOREACH()

FOREACH(RX IN LISTS OUTPUT_NOT_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF ("${ALL_OUTPUT}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] Output unexpectedly matched regex '${RX_EXPANDED}'!\n"
         "STDOUT:\n${ALL_STDOUT}\nSTDERR:\n${ALL_STDERR}")
   ENDIF()
ENDFOREACH()

FOREACH(RX IN LISTS STDOUT_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF (NOT "${ALL_STDOUT}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] STDOUT did not match regex '${RX_EXPANDED}'!\n"
         "STDOUT:\n${ALL_STDOUT}\nSTDERR:\n${ALL_STDERR}")
   ENDIF()
ENDFOREACH()

FOREACH(RX IN LISTS STDOUT_NOT_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF ("${ALL_STDOUT}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] STDOUT unexpectedly matched regex '${RX_EXPANDED}'!\nSTDOUT:\n${ALL_STDOUT}")
   ENDIF()
ENDFOREACH()

FOREACH(RX IN LISTS STDERR_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF (NOT "${ALL_STDERR}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] STDERR did not match regex '${RX_EXPANDED}'!\nSTDERR:\n${ALL_STDERR}")
   ENDIF()
ENDFOREACH()

FOREACH(RX IN LISTS STDERR_NOT_REGEX)
   STRING(CONFIGURE "${RX}" RX_EXPANDED @ONLY)
   IF ("${ALL_STDERR}" MATCHES "${RX_EXPANDED}")
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] STDERR unexpectedly matched regex '${RX_EXPANDED}'!\nSTDERR:\n${ALL_STDERR}")
   ENDIF()
ENDFOREACH()

# ====== Check forbidden & expected files ===================================
FOREACH(REL_FILE IN LISTS FORBIDDEN_FILES)
   RESOLVE_WORK_PATH(TARGET_FILE "${REL_FILE}")
   IF (EXISTS "${TARGET_FILE}")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] Forbidden file exists: ${TARGET_FILE}")
   ENDIF()
ENDFOREACH()

FOREACH(REL_FILE IN LISTS EXPECTED_FILES)
   RESOLVE_WORK_PATH(TARGET_FILE "${REL_FILE}")
   IF (NOT EXISTS "${TARGET_FILE}")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] Expected file does not exist: ${TARGET_FILE}")
   ENDIF()
   FILE(READ "${TARGET_FILE}" FILE_HEX HEX)
   IF ("${FILE_HEX}" STREQUAL "")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] Expected non-empty file is empty: ${TARGET_FILE}")
   ENDIF()
ENDFOREACH()

# ====== Unpack ZIP / ODT archives ==========================================
LIST(LENGTH UNPACK_ZIPS UNPACK_LEN)
IF (UNPACK_LEN GREATER 0)
   ASSERT_EVEN_LIST("UNPACK_ZIPS" "${UNPACK_LEN}")
   MATH(EXPR UNPACK_LAST "${UNPACK_LEN} - 1")
   FOREACH(IDX RANGE 0 ${UNPACK_LAST} 2)
      MATH(EXPR DIR_IDX "${IDX} + 1")
      LIST(GET UNPACK_ZIPS ${IDX}     ARCHIVE_REL)
      LIST(GET UNPACK_ZIPS ${DIR_IDX} DEST_REL)
      RESOLVE_WORK_PATH(ARCHIVE_PATH "${ARCHIVE_REL}")
      RESOLVE_WORK_PATH(DEST_PATH    "${DEST_REL}")
      FILE(MAKE_DIRECTORY "${DEST_PATH}")
      EXECUTE_PROCESS(
         COMMAND "${CMAKE_COMMAND}" -E tar xf "${ARCHIVE_PATH}"
         WORKING_DIRECTORY "${DEST_PATH}"
         RESULT_VARIABLE UNPACK_RES
         ERROR_VARIABLE  UNPACK_ERR
      )
      IF (NOT UNPACK_RES EQUAL 0)
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] Failed to unpack '${ARCHIVE_PATH}':\n${UNPACK_ERR}")
      ENDIF()
   ENDFOREACH()
ENDIF()

# ====== Validate XML / XHTML files with xmllint ============================
FOREACH(REL_XML IN LISTS XMLLINT_FILES)
   IF (NOT DEFINED XMLLINT OR "${XMLLINT}" STREQUAL "")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] XMLLINT is required for XMLLINT_FILES, but was not configured!")
   ENDIF()
   RESOLVE_WORK_PATH(XML_PATH "${REL_XML}")
   IF (NOT EXISTS "${XML_PATH}")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] XML file does not exist: ${XML_PATH}")
   ENDIF()
   PREPARE_OFFLINE_XML(CHECK_XML_PATH "${XML_PATH}")
   EXECUTE_PROCESS(
      COMMAND "${XMLLINT}" --noout --nonet "${CHECK_XML_PATH}"
      RESULT_VARIABLE XML_RES
      ERROR_VARIABLE  XML_ERR
   )
   IF (NOT XML_RES EQUAL 0)
      MESSAGE(FATAL_ERROR
         "[${TEST_NAME}] xmllint validation failed for '${REL_XML}':\n${XML_ERR}")
   ENDIF()
ENDFOREACH()

# ====== Evaluate positive & negative XPath assertions ======================
LIST(LENGTH XPATH_CHECKS XPATH_LEN)
IF (XPATH_LEN GREATER 0)
   IF (NOT DEFINED XMLLINT OR "${XMLLINT}" STREQUAL "")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] XMLLINT is required for XPATH_CHECKS, but was not configured!")
   ENDIF()
   ASSERT_EVEN_LIST("XPATH_CHECKS" "${XPATH_LEN}")
   MATH(EXPR XPATH_LAST "${XPATH_LEN} - 1")
   FOREACH(IDX RANGE 0 ${XPATH_LAST} 2)
      MATH(EXPR EXPR_IDX "${IDX} + 1")
      LIST(GET XPATH_CHECKS ${IDX}      REL_XML)
      LIST(GET XPATH_CHECKS ${EXPR_IDX} XPATH_EXPR)
      RESOLVE_WORK_PATH(XML_PATH "${REL_XML}")
      IF (NOT EXISTS "${XML_PATH}")
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] XML file for XPath check missing: ${XML_PATH}")
      ENDIF()
      PREPARE_OFFLINE_XML(CHECK_XML_PATH "${XML_PATH}")
      EXECUTE_PROCESS(
         COMMAND "${XMLLINT}" --nonet --xpath "${XPATH_EXPR}" "${CHECK_XML_PATH}"
         RESULT_VARIABLE XPATH_RES
         OUTPUT_VARIABLE XPATH_OUT
         ERROR_VARIABLE  XPATH_ERR
      )
      STRING(STRIP "${XPATH_OUT}" XPATH_OUT_STRIPPED)
      IF (NOT XPATH_RES EQUAL 0 OR "${XPATH_OUT_STRIPPED}" STREQUAL "")
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] XPath check failed on '${REL_XML}' for '${XPATH_EXPR}':\n${XPATH_ERR}")
      ENDIF()
   ENDFOREACH()
ENDIF()

LIST(LENGTH XPATH_NOT_CHECKS XPATH_NOT_LEN)
IF (XPATH_NOT_LEN GREATER 0)
   IF (NOT DEFINED XMLLINT OR "${XMLLINT}" STREQUAL "")
      MESSAGE(FATAL_ERROR "[${TEST_NAME}] XMLLINT is required for XPATH_NOT_CHECKS, but was not configured!")
   ENDIF()
   ASSERT_EVEN_LIST("XPATH_NOT_CHECKS" "${XPATH_NOT_LEN}")
   MATH(EXPR XPATH_NOT_LAST "${XPATH_NOT_LEN} - 1")
   FOREACH(IDX RANGE 0 ${XPATH_NOT_LAST} 2)
      MATH(EXPR EXPR_IDX "${IDX} + 1")
      LIST(GET XPATH_NOT_CHECKS ${IDX}      REL_XML)
      LIST(GET XPATH_NOT_CHECKS ${EXPR_IDX} XPATH_EXPR)
      RESOLVE_WORK_PATH(XML_PATH "${REL_XML}")
      IF (NOT EXISTS "${XML_PATH}")
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] XML file for negative XPath check missing: ${XML_PATH}")
      ENDIF()
      PREPARE_OFFLINE_XML(CHECK_XML_PATH "${XML_PATH}")
      EXECUTE_PROCESS(
         COMMAND "${XMLLINT}" --nonet --xpath "${XPATH_EXPR}" "${CHECK_XML_PATH}"
         RESULT_VARIABLE XPATH_RES
         OUTPUT_VARIABLE XPATH_OUT
         ERROR_VARIABLE  XPATH_ERR
      )
      STRING(STRIP "${XPATH_OUT}" XPATH_OUT_STRIPPED)
      IF (XPATH_RES EQUAL 0 AND NOT "${XPATH_OUT_STRIPPED}" STREQUAL "")
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] Negative XPath check unexpectedly matched on '${REL_XML}' for '${XPATH_EXPR}':\n"
            "${XPATH_OUT_STRIPPED}")
      ENDIF()
   ENDFOREACH()
ENDIF()

# ====== Check file content regexes =========================================
LIST(LENGTH FILE_REGEX_CHECKS FRX_LEN)
IF (FRX_LEN GREATER 0)
   ASSERT_EVEN_LIST("FILE_REGEX_CHECKS" "${FRX_LEN}")
   MATH(EXPR FRX_LAST "${FRX_LEN} - 1")
   FOREACH(IDX RANGE 0 ${FRX_LAST} 2)
      MATH(EXPR RX_IDX "${IDX} + 1")
      LIST(GET FILE_REGEX_CHECKS ${IDX}    REL_FILE)
      LIST(GET FILE_REGEX_CHECKS ${RX_IDX} FILE_RX)
      STRING(CONFIGURE "${FILE_RX}" FILE_RX_EXPANDED @ONLY)
      RESOLVE_WORK_PATH(TARGET_FILE "${REL_FILE}")
      IF (NOT EXISTS "${TARGET_FILE}")
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] File for regex check missing: ${TARGET_FILE}")
      ENDIF()
      FILE(READ "${TARGET_FILE}" FILE_TEXT)
      IF (NOT "${FILE_TEXT}" MATCHES "${FILE_RX_EXPANDED}")
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] File '${REL_FILE}' did not match regex '${FILE_RX_EXPANDED}'!\n"
            "STDERR:\n${ALL_STDERR}\nFILE CONTENT:\n${FILE_TEXT}")
      ENDIF()
   ENDFOREACH()
ENDIF()

LIST(LENGTH FILE_NOT_REGEX_CHECKS FNRX_LEN)
IF (FNRX_LEN GREATER 0)
   ASSERT_EVEN_LIST("FILE_NOT_REGEX_CHECKS" "${FNRX_LEN}")
   MATH(EXPR FNRX_LAST "${FNRX_LEN} - 1")
   FOREACH(IDX RANGE 0 ${FNRX_LAST} 2)
      MATH(EXPR RX_IDX "${IDX} + 1")
      LIST(GET FILE_NOT_REGEX_CHECKS ${IDX}    REL_FILE)
      LIST(GET FILE_NOT_REGEX_CHECKS ${RX_IDX} FILE_RX)
      STRING(CONFIGURE "${FILE_RX}" FILE_RX_EXPANDED @ONLY)
      RESOLVE_WORK_PATH(TARGET_FILE "${REL_FILE}")
      IF (NOT EXISTS "${TARGET_FILE}")
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] File for negative regex check missing: ${TARGET_FILE}")
      ENDIF()
      FILE(READ "${TARGET_FILE}" FILE_TEXT)
      IF ("${FILE_TEXT}" MATCHES "${FILE_RX_EXPANDED}")
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] File '${REL_FILE}' unexpectedly matched regex '${FILE_RX_EXPANDED}'!")
      ENDIF()
   ENDFOREACH()
ENDIF()

# ====== Exact & BibTeX-normalized file comparisons =========================
LIST(LENGTH COMPARE_FILES CMP_LEN)
IF (CMP_LEN GREATER 0)
   ASSERT_EVEN_LIST("COMPARE_FILES" "${CMP_LEN}")
   MATH(EXPR CMP_LAST "${CMP_LEN} - 1")
   FOREACH(IDX RANGE 0 ${CMP_LAST} 2)
      MATH(EXPR B_IDX "${IDX} + 1")
      LIST(GET COMPARE_FILES ${IDX}   REL_A)
      LIST(GET COMPARE_FILES ${B_IDX} REL_B)
      RESOLVE_WORK_PATH(FILE_A "${REL_A}")
      RESOLVE_WORK_PATH(FILE_B "${REL_B}")
      EXECUTE_PROCESS(
         COMMAND "${CMAKE_COMMAND}" -E compare_files "${FILE_A}" "${FILE_B}"
         RESULT_VARIABLE CMP_RES
      )
      IF (NOT CMP_RES EQUAL 0)
         MESSAGE(FATAL_ERROR "[${TEST_NAME}] Files differ: '${REL_A}' vs '${REL_B}'!")
      ENDIF()
   ENDFOREACH()
ENDIF()

LIST(LENGTH COMPARE_BIB_FILES CMP_BIB_LEN)
IF (CMP_BIB_LEN GREATER 0)
   ASSERT_EVEN_LIST("COMPARE_BIB_FILES" "${CMP_BIB_LEN}")
   MATH(EXPR CMP_BIB_LAST "${CMP_BIB_LEN} - 1")
   FOREACH(IDX RANGE 0 ${CMP_BIB_LAST} 2)
      MATH(EXPR B_IDX "${IDX} + 1")
      LIST(GET COMPARE_BIB_FILES ${IDX}   REL_A)
      LIST(GET COMPARE_BIB_FILES ${B_IDX} REL_B)
      RESOLVE_WORK_PATH(FILE_A "${REL_A}")
      RESOLVE_WORK_PATH(FILE_B "${REL_B}")
      FILE(READ "${FILE_A}" BIB_A)
      FILE(READ "${FILE_B}" BIB_B)
      # Strip BibTeX comment lines (e.g. timestamp/source header comments) before comparing:
      STRING(REGEX REPLACE "(^|\n)[ \t]*%[^\n]*" "" BIB_A_NORM "${BIB_A}")
      STRING(REGEX REPLACE "(^|\n)[ \t]*%[^\n]*" "" BIB_B_NORM "${BIB_B}")
      STRING(STRIP "${BIB_A_NORM}" BIB_A_NORM)
      STRING(STRIP "${BIB_B_NORM}" BIB_B_NORM)
      IF (NOT "${BIB_A_NORM}" STREQUAL "${BIB_B_NORM}")
         MESSAGE(FATAL_ERROR
            "[${TEST_NAME}] Normalized BibTeX files differ: '${REL_A}' vs '${REL_B}'!")
      ENDIF()
   ENDFOREACH()
ENDIF()
