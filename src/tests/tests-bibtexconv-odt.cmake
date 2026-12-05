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


# ====== Argument count & error propagation tests ===========================
ADD_CLI_TEST(
   NAME          bibtexconv-odt-no-args
   LABELS        bibtexconv-odt
   COMMAND       "${TEST_BIN_DIR}/bibtexconv-odt"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "Usage:.*Template_ODT Output_ODT BibTeX_File Export_Script"
)

ADD_CLI_TEST(
   NAME          bibtexconv-odt-too-few-args
   LABELS        bibtexconv-odt
   COMMAND       "${TEST_BIN_DIR}/bibtexconv-odt"
                 "${EXAMPLES_DIR}/ODT-Template.odt"
                 "Output.odt"
                 "${TESTDATA_DIR}/TestReferences.bib"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "Usage:"
)

ADD_CLI_TEST(
   NAME          bibtexconv-odt-too-many-args
   LABELS        bibtexconv-odt
   COMMAND       "${TEST_BIN_DIR}/bibtexconv-odt"
                 "${EXAMPLES_DIR}/ODT-Template.odt"
                 "Output.odt"
                 "${TESTDATA_DIR}/TestReferences.bib"
                 "${EXAMPLES_DIR}/odt-example.export"
                 "extra-arg"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "Usage:"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-missing-template
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "nonexistent-template.odt"
                   "Output.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-corrupt-template
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${TESTDATA_DIR}/BrokenReferences.bib"
                   "Output.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-missing-output-parent-dir
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "nonexistent-subdir/Output.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "nonexistent-subdir/Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-missing-bibtex
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "Output.odt"
                   "nonexistent.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-missing-export-script
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "Output.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "nonexistent.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-broken-bibtex
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "Output.odt"
                   "${TESTDATA_DIR}/BrokenReferences.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

ADD_CLI_TEST(
   NAME            bibtexconv-odt-broken-export-script
   LABELS          bibtexconv-odt
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "Output.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "${TESTDATA_DIR}/broken.export"
   EXPECTED_EXIT   NONZERO
   FORBIDDEN_FILES "Output.odt"
)

# ====== End-to-end ODT generation & XML archive validation =================
ADD_CLI_TEST(
   NAME           bibtexconv-odt-generate-test-references
   LABELS         bibtexconv-odt
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "TestPublications.odt"
                  "${TESTDATA_DIR}/TestReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_FILES "TestPublications.odt"
   UNPACK_ZIPS    "TestPublications.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   XPATH_CHECKS
      "unpacked/content.xml" "//*[local-name()='document-content']"
      "unpacked/content.xml" "//*[local-name()='body']"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Dreibholz"
)

ADD_CLI_TEST(
   NAME           bibtexconv-odt-unicode-references
   LABELS         bibtexconv-odt
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "UnicodePublications.odt"
                  "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_FILES "UnicodePublications.odt"
   UNPACK_ZIPS    "UnicodePublications.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   XPATH_CHECKS
      "unpacked/content.xml" "//*[local-name()='document-content']"
      "unpacked/content.xml" "//*[local-name()='p']"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Müller, Jane and Researcher, Unmapped"
      "unpacked/content.xml" "Ødegård, Søren@SEMICOLON@ Lindström, Åsa and Côté, François"
      "unpacked/content.xml" "\\(23@ODT_NBSP@pages, 🇬🇧\\)"
      "unpacked/content.xml" "\\(15@ODT_NBSP@pages, 🇬🇧\\)"
      "unpacked/content.xml" "\\(🇬🇧\\)"
   FILE_NOT_REGEX_CHECKS
      "unpacked/content.xml" "\\(,"
      "unpacked/content.xml" "pages🇬🇧"
)

ADD_CLI_TEST(
   NAME           bibtexconv-odt-paths-with-spaces
   LABELS         bibtexconv-odt
   STAGE_FILES
      "${EXAMPLES_DIR}/ODT-Template.odt"
      "${TESTDATA_DIR}/TestReferences.bib"
      "${EXAMPLES_DIR}/odt-example.export"
   RENAME_FILES
      "ODT-Template.odt"   "Template With Spaces.odt"
      "TestReferences.bib" "References With Spaces.bib"
      "odt-example.export" "Export With Spaces.export"
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "Template With Spaces.odt"
                  "Output With Spaces.odt"
                  "References With Spaces.bib"
                  "Export With Spaces.export"
   EXPECTED_FILES "Output With Spaces.odt"
   UNPACK_ZIPS    "Output With Spaces.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
)

ADD_CLI_TEST(
   NAME           bibtexconv-odt-rserpool-references
   LABELS         bibtexconv-odt
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "RSerPoolPublications.odt"
                  "${EXAMPLES_DIR}/RSerPool.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_FILES "RSerPoolPublications.odt"
   UNPACK_ZIPS    "RSerPoolPublications.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Reliable Server Pooling"
   FILE_NOT_REGEX_CHECKS
      "unpacked/content.xml" "\\(,"
      "unpacked/content.xml" "pages🇬🇧"
)

ADD_CLI_TEST(
   NAME           bibtexconv-odt-generate-example-references
   LABELS         bibtexconv-odt
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "MyPublications.odt"
                  "${EXAMPLES_DIR}/ExampleReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_FILES "MyPublications.odt"
   UNPACK_ZIPS    "MyPublications.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   XPATH_CHECKS
      "unpacked/content.xml" "//*[local-name()='document-content']"
      "unpacked/content.xml" "//*[local-name()='body']"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Dreibholz"
   FILE_NOT_REGEX_CHECKS
      "unpacked/content.xml" "\\(,"
      "unpacked/content.xml" "pages🇬🇧"
)
