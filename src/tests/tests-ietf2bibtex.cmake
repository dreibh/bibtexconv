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


# ====== Offline syntax, CLI flags, unknown type & blacklist tests ==========
ADD_CLI_TEST(
   NAME        ietf2bibtex-syntax
   LABELS      ietf2bibtex
   STAGE_FILES "${TEST_BIN_DIR}/ietf2bibtex"
   COMMAND     "${PYTHON3}" -m py_compile "ietf2bibtex"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-help-short
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" -h
   STDOUT_REGEX "Usage:"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-help-long
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" --help
   STDOUT_REGEX "Usage:"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-version-short
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" -v
   STDOUT_REGEX "^IETF2BibTeX ${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-version-long
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" --version
   STDOUT_REGEX "^IETF2BibTeX ${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-no-args
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: No document specified!"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-options-without-document
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --quiet --no-authors-fix-file
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: No document specified!"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-invalid-option
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --definitely-invalid-option
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR:"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-missing-authors-fix-arg
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -a
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR:.*requires argument"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-document-type
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --no-authors-fix-file INVALIDDOC123
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type INVALIDDOC123!"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-numeric-document
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -n 5351
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type 5351!"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-nonnumeric-rfc
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -n RFCxyz
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type RFCxyz!"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-blacklisted-document
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" draft-ietf-rserpool-arch
   STDERR_REGEX "NOTE: draft-ietf-rserpool-arch is blacklisted"
)

ADD_CLI_TEST(
   NAME             ietf2bibtex-multiple-blacklisted-documents
   LABELS           ietf2bibtex
   COMMAND          "${TEST_BIN_DIR}/ietf2bibtex" -q
                    draft-ahmed-lssctp
                    draft-ietf-rserpool-mib
   STDERR_REGEX
      "NOTE: draft-ahmed-lssctp is blacklisted"
      "NOTE: draft-ietf-rserpool-mib is blacklisted"
   STDOUT_NOT_REGEX "@TechReport"
)

ADD_CLI_TEST(
   NAME         ietf2bibtex-option-precedence-no-fix-overrides-file
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex"
                -a nonexistent-authors-fix.list
                -n
                draft-ietf-rserpool-arch
   STDERR_REGEX "NOTE: draft-ietf-rserpool-arch is blacklisted"
)

# ====== Online IETF retrieval & bibtexconv round-trip tests ================
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-rfc5351-no-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet --no-authors-fix-file RFC5351
   OUTPUT_FILE       "RFC5351.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "RFC5351.bib"
                     "--export-to-separate-xmls=reference." --non-interactive
   EXPECTED_FILES    "RFC5351.bib" "reference.RFC5351.xml"
   XMLLINT_FILES     "reference.RFC5351.xml"
   FILE_REGEX_CHECKS
      "RFC5351.bib" "@TechReport\\{[ \t]*RFC5351,"
      "RFC5351.bib" "issn[ \t]*=[ \t]*\"2070-1721\""
      "RFC5351.bib" "institution[ \t]*=[ \t]*\"IETF\""
)

ADD_CLI_TEST(
   NAME             ietf2bibtex-network-quiet-suppresses-progress
   LABELS           ietf2bibtex network
   RESOURCE_LOCK    ietf2bibtex-cache
   COMMAND          "${TEST_BIN_DIR}/ietf2bibtex" -q -n RFC5351
   OUTPUT_FILE      "RFC5351-quiet.bib"
   EXPECTED_FILES   "RFC5351-quiet.bib"
   STDERR_NOT_REGEX "(Fetching |Using cached |NOTE: Using authors fix file)"
)

ADD_CLI_TEST(
   NAME              ietf2bibtex-network-rfc5351-authors-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --verbose
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     RFC5351
   OUTPUT_FILE       "RFC5351-fixed.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "RFC5351-fixed.bib"
                     "--export-to-bibtex=RFC5351-reexported.bib" --non-interactive
   STDERR_REGEX      "NOTE: Using authors fix file"
   EXPECTED_FILES    "RFC5351-fixed.bib" "RFC5351-reexported.bib"
)

ADD_CLI_TEST(
   NAME              ietf2bibtex-network-default-cwd-authors-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   STAGE_FILES       "${TESTDATA_DIR}/CustomAuthorsFix.list"
   RENAME_FILES      "CustomAuthorsFix.list" "authors-fix.list"
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" -w RFC5351
   OUTPUT_FILE       "RFC5351-cwd.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "RFC5351-cwd.bib"
                     "--export-to-bibtex=RFC5351-cwd-checked.bib" --non-interactive
   STDERR_REGEX
      "NOTE: Using authors fix file authors-fix.list"
      "Fix\\(authors-fix\\.list\\):"
   EXPECTED_FILES    "RFC5351-cwd.bib" "RFC5351-cwd-checked.bib"
   FILE_REGEX_CHECKS
      "RFC5351-cwd.bib" "Dreibholz-CustomUTF8"
)

ADD_CLI_TEST(
   NAME              ietf2bibtex-network-multiple-rfcs
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     rfc5351 RFC5352
   OUTPUT_FILE       "MultiRFC.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "MultiRFC.bib"
                     "--export-to-bibtex=MultiRFC-checked.bib" --non-interactive
   EXPECTED_FILES    "MultiRFC.bib" "MultiRFC-checked.bib"
   FILE_REGEX_CHECKS
      "MultiRFC.bib" "@TechReport\\{[ \t]*RFC5351,"
      "MultiRFC.bib" "@TechReport\\{[ \t]*RFC5352,"
)

ADD_CLI_TEST(
   NAME              ietf2bibtex-network-internet-draft
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     draft-dreibholz-rserpool-delay
   OUTPUT_FILE       "Draft.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "Draft.bib"
                     "--export-to-bibtex=Draft-checked.bib" --non-interactive
   EXPECTED_FILES    "Draft.bib" "Draft-checked.bib"
   FILE_REGEX_CHECKS
      "Draft.bib" "@TechReport\\{[ \t]*draft-dreibholz-rserpool-delay"
      "Draft.bib" "type[ \t]*=[ \t]*\"Internet Draft\""
)

ADD_CLI_TEST(
   NAME              ietf2bibtex-network-versioned-internet-draft
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" -q
                     -a "${EXAMPLES_DIR}/authors-fix.list"
                     draft-dreibholz-rserpool-delay-00
   OUTPUT_FILE       "Draft00.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "Draft00.bib"
                     "--export-to-bibtex=Draft00-checked.bib" --non-interactive
   EXPECTED_FILES    "Draft00.bib" "Draft00-checked.bib"
   FILE_REGEX_CHECKS
      "Draft00.bib" "@TechReport\\{[ \t]*draft-dreibholz-rserpool-delay-00,"
      "Draft00.bib" "type[ \t]*=[ \t]*\"Internet Draft\""
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-network-nonexistent-draft
   LABELS        ietf2bibtex network
   RESOURCE_LOCK ietf2bibtex-cache
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -q -n
                 draft-nonexistent-bibtexconv-test-00
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Failed to get XML information"
)

ADD_CLI_TEST(
   NAME          ietf2bibtex-network-missing-authors-fix-file
   LABELS        ietf2bibtex network
   RESOURCE_LOCK ietf2bibtex-cache
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --quiet
                 --authors-fix-file "nonexistent-authors-fix.list"
                 RFC5351
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unable to load authors fix file"
)
