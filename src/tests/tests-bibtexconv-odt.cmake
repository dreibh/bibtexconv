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

SET(BIBTEXCONV_ODT_USAGE_REGEX
    "Usage:[^\r\n]*([\r\n]+[^\r\n]*)?([\r\n]+[^\r\n]*)?Template_ODT[^\r\n]*Output_ODT[^\r\n]*BibTeX_File[^\r\n]*Export_Script")


# ====== CLI --help and -h ==================================================
ADD_CLI_TEST(
   NAME             bibtexconv-odt-help
   LABELS           bibtexconv-odt
   COMMAND          "${TEST_BIN_DIR}/bibtexconv-odt" --help
   STDOUT_NOT_REGEX "."
   STDERR_REGEX     "${BIBTEXCONV_ODT_USAGE_REGEX}"
)

ADD_CLI_TEST(
   NAME             bibtexconv-odt-help-short
   LABELS           bibtexconv-odt
   COMMAND          "${TEST_BIN_DIR}/bibtexconv-odt" -h
   STDOUT_NOT_REGEX "."
   STDERR_REGEX     "${BIBTEXCONV_ODT_USAGE_REGEX}"
)

# ====== CLI --version and -v ===============================================
ADD_CLI_TEST(
   NAME         bibtexconv-odt-version
   LABELS       bibtexconv-odt
   COMMAND      "${TEST_BIN_DIR}/bibtexconv-odt" --version
   STDOUT_REGEX "^bibtexconv-odt [0-9]+\\.[0-9]+\\.[0-9]+"
)

ADD_CLI_TEST(
   NAME         bibtexconv-odt-version-short
   LABELS       bibtexconv-odt
   COMMAND      "${TEST_BIN_DIR}/bibtexconv-odt" -v
   STDOUT_REGEX "^bibtexconv-odt [0-9]+\\.[0-9]+\\.[0-9]+"
)

# ====== Invalid CLI options ================================================
ADD_CLI_TEST(
   NAME             bibtexconv-odt-invalid-option
   LABELS           bibtexconv-odt
   COMMAND          "${TEST_BIN_DIR}/bibtexconv-odt" --invalid-option
   EXPECTED_EXIT    NONZERO
   COMMAND_2        "${TEST_BIN_DIR}/bibtexconv-odt" -x
   EXPECTED_EXIT_2  NONZERO
   STDOUT_NOT_REGEX "."
   STDERR_REGEX     "${BIBTEXCONV_ODT_USAGE_REGEX}"
)

# ====== Missing CLI arguments (0 arguments) ================================
ADD_CLI_TEST(
   NAME          bibtexconv-odt-no-args
   LABELS        bibtexconv-odt
   COMMAND       "${TEST_BIN_DIR}/bibtexconv-odt"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "${BIBTEXCONV_ODT_USAGE_REGEX}"
)

# ====== 1-argument and 2-argument usage errors =============================
ADD_CLI_TEST(
   NAME             bibtexconv-odt-one-or-two-args
   LABELS           bibtexconv-odt
   COMMAND          "${TEST_BIN_DIR}/bibtexconv-odt" "${EXAMPLES_DIR}/ODT-Template.odt"
   EXPECTED_EXIT    NONZERO
   COMMAND_2        "${TEST_BIN_DIR}/bibtexconv-odt" "${EXAMPLES_DIR}/ODT-Template.odt" "Output.odt"
   EXPECTED_EXIT_2  NONZERO
   STDOUT_NOT_REGEX "."
   STDERR_REGEX     "${BIBTEXCONV_ODT_USAGE_REGEX}"
   FORBIDDEN_FILES  "Output.odt"
)

# ====== Too few CLI arguments (3 arguments) ================================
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

# ====== Too many CLI arguments (5 arguments) ===============================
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

# ====== Nonexistent template ODT file ======================================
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

# ====== Corrupt (non-ZIP) template ODT file ================================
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

# ====== Nonexistent destination parent directory for Output_ODT ============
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

# ====== Nonexistent BibTeX input file ======================================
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

# ====== Nonexistent export script file =====================================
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

# ====== Malformed BibTeX input file ========================================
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

# ====== Malformed export script file =======================================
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

# ====== Empty BibTeX file and missing cited publication key ================
ADD_CLI_TEST(
   NAME   bibtexconv-odt-empty-bibtex-and-missing-cited-key
   LABELS bibtexconv-odt
   WRITE_FILES
      "Empty.bib"           "@EMPTY@"
      "missing-cite.export" "cite NonExistentKey2026\nexport\n"
   COMMAND         "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "EmptyOut.odt"
                   "Empty.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "MissingCiteOut.odt"
                   "${TESTDATA_DIR}/TestReferences.bib"
                   "missing-cite.export"
   EXPECTED_EXIT_2 NONZERO
   STDERR_REGEX    "ERROR: Publication 'NonExistentKey2026' not found!"
   FORBIDDEN_FILES "EmptyOut.odt" "MissingCiteOut.odt"
)

# ====== End-to-end ODT generation (TestReferences.bib) =====================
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

# ====== End-to-end ODT generation with Unicode and LaTeX accents ===========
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

# ====== Filenames containing spaces across all four arguments ==============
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

# ====== Overwrite existing ODT and preserve existing ODT on error ==========
ADD_CLI_TEST(
   NAME           bibtexconv-odt-overwrite-existing-and-preserve-on-failure
   LABELS         bibtexconv-odt
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "Target.odt"
                  "${TESTDATA_DIR}/SingleEntry.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   COMMAND_2      "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "Target.odt"
                  "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   COMMAND_3      "${TEST_BIN_DIR}/bibtexconv-odt"
                  "${EXAMPLES_DIR}/ODT-Template.odt"
                  "Target.odt"
                  "${TESTDATA_DIR}/BrokenReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT_3 NONZERO
   EXPECTED_FILES "Target.odt"
   UNPACK_ZIPS    "Target.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/meta.xml"
      "unpacked/META-INF/manifest.xml"
   FILE_REGEX_CHECKS
      "unpacked/mimetype"    "^application/vnd\\.oasis\\.opendocument\\.text"
      "unpacked/content.xml" "Müller, Jane and Researcher, Unmapped"
   FILE_NOT_REGEX_CHECKS
      "unpacked/content.xml" "5351"
)

# ====== Read-only (0444) template ODT and repeated output overwrite ========
ADD_CLI_TEST(
   NAME        bibtexconv-odt-readonly-template-and-reoverwrite
   LABELS      bibtexconv-odt
   STAGE_FILES "${EXAMPLES_DIR}/ODT-Template.odt"
   WRITE_FILES
      "make_readonly.py" [=[
import os
import sys

os.chmod(sys.argv[1], 0o444)
]=]
   COMMAND        "${PYTHON3}" "make_readonly.py" "ODT-Template.odt"
   COMMAND_2      "${TEST_BIN_DIR}/bibtexconv-odt"
                  "ODT-Template.odt"
                  "FromReadOnly.odt"
                  "${TESTDATA_DIR}/SingleEntry.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   COMMAND_3      "${TEST_BIN_DIR}/bibtexconv-odt"
                  "ODT-Template.odt"
                  "FromReadOnly.odt"
                  "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                  "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_FILES "FromReadOnly.odt"
   UNPACK_ZIPS    "FromReadOnly.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Müller, Jane"
   FILE_NOT_REGEX_CHECKS
      "unpacked/content.xml" "5351"
)

# ====== Temporary directory cleanup when TMPDIR contains spaces ============
ADD_CLI_TEST(
   NAME      bibtexconv-odt-tmpdir-cleanup-and-spaces-in-tmpdir
   LABELS    bibtexconv-odt
   MAKE_DIRS "tmp with spaces"
   WRITE_FILES
      "run_with_tmpdir.py" [=[
import os
import subprocess
import sys

env = dict(os.environ)
env["TMPDIR"] = os.path.abspath(sys.argv[1])
sys.exit(subprocess.call(sys.argv[2:], env=env))
]=]
      "check_no_leftovers.py" [=[
import glob
import sys

leftovers = glob.glob("tmp/bibtexconv-odt.*") + glob.glob("tmp with spaces/bibtexconv-odt.*")
if leftovers:
    sys.stderr.write("Leftover temp dirs: " + str(leftovers) + "\n")
    sys.exit(1)
sys.exit(0)
]=]
   COMMAND         "${PYTHON3}" "run_with_tmpdir.py" "tmp with spaces"
                   "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${EXAMPLES_DIR}/ODT-Template.odt"
                   "TmpSpaceOut.odt"
                   "${TESTDATA_DIR}/SingleEntry.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   COMMAND_2       "${PYTHON3}" "run_with_tmpdir.py" "tmp with spaces"
                   "${TEST_BIN_DIR}/bibtexconv-odt"
                   "${TESTDATA_DIR}/BrokenReferences.bib"
                   "ShouldNotExist.odt"
                   "${TESTDATA_DIR}/SingleEntry.bib"
                   "${EXAMPLES_DIR}/odt-example.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "${PYTHON3}" "check_no_leftovers.py"
   EXPECTED_FILES  "TmpSpaceOut.odt"
   FORBIDDEN_FILES "ShouldNotExist.odt"
)

# ====== Leading-hyphen/quoted filenames and relative include resolution ====
ADD_CLI_TEST(
   NAME   bibtexconv-odt-leading-dash-quotes-and-relative-include
   LABELS bibtexconv-odt
   STAGE_FILES
      "${EXAMPLES_DIR}/ODT-Template.odt"
      "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
      "${EXAMPLES_DIR}/odt-example.export"
   RENAME_FILES
      "ODT-Template.odt"                "-Template's.odt"
      "UnicodeAndMappingReferences.bib" "-Refs'2025.bib"
   WRITE_FILES
      "-wrapper's.export" "include odt-example.export\n"
   COMMAND        "${TEST_BIN_DIR}/bibtexconv-odt"
                  "--"
                  "-Template's.odt"
                  "-Output's.odt"
                  "-Refs'2025.bib"
                  "-wrapper's.export"
   EXPECTED_FILES "-Output's.odt"
   UNPACK_ZIPS    "-Output's.odt" "unpacked"
   XMLLINT_FILES
      "unpacked/content.xml"
      "unpacked/styles.xml"
      "unpacked/META-INF/manifest.xml"
   FILE_REGEX_CHECKS
      "unpacked/content.xml" "Müller, Jane"
)

# ====== End-to-end ODT generation (RSerPool.bib) ===========================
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

# ====== End-to-end ODT generation (ExampleReferences.bib) ==================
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
