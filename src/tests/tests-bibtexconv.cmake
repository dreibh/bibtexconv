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

SET(HEX8 "[0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F][0-9a-fA-F]")
SET(MD5_HEX_REGEX "${HEX8}${HEX8}${HEX8}${HEX8}")


# ====== CLI smoke & negative tests =========================================
ADD_CLI_TEST(
   NAME         bibtexconv-help
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" --help
   OUTPUT_REGEX "Usage:"
)

ADD_CLI_TEST(
   NAME         bibtexconv-version
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" --version
   STDOUT_REGEX "${BUILD_MAJOR}\\.${BUILD_MINOR}\\.${BUILD_PATCH}"
)

ADD_CLI_TEST(
   NAME          bibtexconv-no-args
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>"
   EXPECTED_EXIT NONZERO
)

ADD_CLI_TEST(
   NAME          bibtexconv-invalid-option
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" --definitely-invalid-option
   EXPECTED_EXIT NONZERO
)

ADD_CLI_TEST(
   NAME          bibtexconv-missing-input
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" nonexistent.bib --non-interactive
   EXPECTED_EXIT NONZERO
)

ADD_CLI_TEST(
   NAME          bibtexconv-broken-bibtex
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/BrokenReferences.bib" --non-interactive
   EXPECTED_EXIT NONZERO
)

ADD_CLI_TEST(
   NAME          bibtexconv-broken-export-script
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
   INPUT_FILE    "${TESTDATA_DIR}/broken.export"
   EXPECTED_EXIT NONZERO
)

ADD_CLI_TEST(
   NAME          bibtexconv-missing-mapping-file
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                 "--mapping=author-url:nonexistent-authors.list:Name:URL"
                 --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== BibTeX parsing & lossless round-trip tests =========================
ADD_CLI_TEST(
   NAME              bibtexconv-roundtrip-test-references
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                     "--export-to-bibtex=pass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "pass1.bib"
                     "--export-to-bibtex=pass2.bib" --non-interactive
   EXPECTED_FILES    "pass1.bib" "pass2.bib"
   COMPARE_BIB_FILES "pass1.bib" "pass2.bib"
   FILE_REGEX_CHECKS
      "pass1.bib" "TestPaper2025"
      "pass1.bib" "TestBook2024"
      "pass1.bib" "TestRFC5351"
      "pass1.bib" "978-0-306-40615-7"
      "pass1.bib" "2070-1721"
)

ADD_CLI_TEST(
   NAME              bibtexconv-roundtrip-example-references
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib"
                     "--export-to-bibtex=pass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "pass1.bib"
                     "--export-to-bibtex=pass2.bib" --non-interactive
   EXPECTED_FILES    "pass1.bib" "pass2.bib"
   COMPARE_BIB_FILES "pass1.bib" "pass2.bib"
   FILE_REGEX_CHECKS
      "pass1.bib" "Globecom2010"
)

ADD_CLI_TEST(
   NAME              bibtexconv-roundtrip-rserpool-references
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/RSerPool.bib"
                     "--export-to-bibtex=pass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "pass1.bib"
                     "--export-to-bibtex=pass2.bib" --non-interactive
   EXPECTED_FILES    "pass1.bib" "pass2.bib"
   COMPARE_BIB_FILES "pass1.bib" "pass2.bib"
)

# ====== Separate BibTeX & IETF XML file exports ============================
ADD_CLI_TEST(
   NAME           bibtexconv-separate-bibtexs
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                  "--export-to-separate-bibtexs=entry-" --non-interactive
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "entry-TestPaper2025.bib"
                  "--export-to-bibtex=rechecked.bib" --non-interactive
   EXPECTED_FILES
      "entry-TestPaper2025.bib"
      "entry-TestBook2024.bib"
      "entry-TestRFC5351.bib"
      "rechecked.bib"
)

ADD_CLI_TEST(
   NAME          bibtexconv-separate-xmls
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                 "--export-to-separate-xmls=reference." --non-interactive
   EXPECTED_FILES
      "reference.TestPaper2025.xml"
      "reference.TestBook2024.xml"
      "reference.TestRFC5351.xml"
   XMLLINT_FILES
      "reference.TestPaper2025.xml"
      "reference.TestBook2024.xml"
      "reference.TestRFC5351.xml"
   XPATH_CHECKS
      "reference.TestPaper2025.xml" "//*[local-name()='reference']"
      "reference.TestPaper2025.xml" "//*[local-name()='title']"
      "reference.TestRFC5351.xml"   "//*[local-name()='author']"
)

ADD_CLI_TEST(
   NAME           bibtexconv-separate-xmls-example-references
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib"
                  "--export-to-separate-xmls=reference." --non-interactive
   EXPECTED_FILES "reference.Globecom2010.xml"
   XMLLINT_FILES  "reference.Globecom2010.xml"
)

# ====== Export scripts (Text, YAML, Markdown, XHTML 1.1, ODT XML) ==========
ADD_CLI_TEST(
   NAME              bibtexconv-export-text
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE        "${EXAMPLES_DIR}/text-example.export"
   OUTPUT_FILE       "MyPublications.txt"
   EXPECTED_FILES    "MyPublications.txt"
   FILE_REGEX_CHECKS "MyPublications.txt" "Dreibholz"
)

ADD_CLI_TEST(
   NAME              bibtexconv-export-yaml
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE        "${EXAMPLES_DIR}/yaml-example.export"
   OUTPUT_FILE       "MyPublications.yaml"
   EXPECTED_FILES    "MyPublications.yaml"
   FILE_REGEX_CHECKS "MyPublications.yaml" "Dreibholz"
)

ADD_CLI_TEST(
   NAME              bibtexconv-export-markdown
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib"
                     "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                     --quiet
   INPUT_FILE        "${EXAMPLES_DIR}/md-example.export"
   OUTPUT_FILE       "MyPublications.md"
   EXPECTED_FILES    "MyPublications.md"
   FILE_REGEX_CHECKS
      "MyPublications.md" "Dreibholz"
      "MyPublications.md" "https?://"
)

ADD_CLI_TEST(
   NAME           bibtexconv-export-web1-script
   LABELS         bibtexconv
   STAGE_FILES
      "${EXAMPLES_DIR}/authors.list"
      "${EXAMPLES_DIR}/get-author-url"
      "${EXAMPLES_DIR}/publication-list-treeview.js"
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/web-example1.export"
   OUTPUT_FILE    "MyPublications1.html"
   EXPECTED_FILES "MyPublications1.html"
   XMLLINT_FILES  "MyPublications1.html"
   XPATH_CHECKS
      "MyPublications1.html" "//*[local-name()='html']"
      "MyPublications1.html" "//*[local-name()='a' and @href]"
)

ADD_CLI_TEST(
   NAME           bibtexconv-export-web2-mapping
   LABELS         bibtexconv
   STAGE_FILES    "${EXAMPLES_DIR}/publication-list-treeview.js"
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib"
                  "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                  --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/web-example2.export"
   OUTPUT_FILE    "MyPublications2.html"
   EXPECTED_FILES "MyPublications2.html"
   XMLLINT_FILES  "MyPublications2.html"
   XPATH_CHECKS
      "MyPublications2.html" "//*[local-name()='html']"
      "MyPublications2.html" "//*[local-name()='a' and @href]"
)

ADD_CLI_TEST(
   NAME           bibtexconv-export-web-rserpool
   LABELS         bibtexconv
   STAGE_FILES
      "${EXAMPLES_DIR}/authors.list"
      "${EXAMPLES_DIR}/get-author-url"
      "${EXAMPLES_DIR}/publication-list-treeview.js"
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/RSerPool.bib"
                  "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                  --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/web-rserpool.export"
   OUTPUT_FILE    "RSerPool.html"
   EXPECTED_FILES "RSerPool.html"
   XMLLINT_FILES  "RSerPool.html"
   XPATH_CHECKS   "RSerPool.html" "//*[local-name()='html']"
)

ADD_CLI_TEST(
   NAME           bibtexconv-export-odt-xml
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/odt-example.export"
   OUTPUT_FILE    "content.xml"
   EXPECTED_FILES "content.xml"
   XMLLINT_FILES  "content.xml"
   XPATH_CHECKS   "content.xml" "//*[local-name()='document-content']"
)

# ====== Offline loopback URL check & local download mirroring ==============
ADD_CLI_TEST(
   NAME              bibtexconv-check-local-urls
   LABELS            bibtexconv
   MAKE_DIRS         "Downloads"
   PAYLOAD_FILE      "payloads/sample-paper.pdf"
   PAYLOAD_CONTENT   "%PDF-1.4\n%BibTeXConv offline URL check payload\n%%EOF\n"
   COMMAND           "${PYTHON3}" "${CMAKE_CURRENT_SOURCE_DIR}/with-http-server.py"
                     "payloads"
                     "${TESTDATA_DIR}/LocalURLReferences.bib.in"
                     "LocalURLReferences.bib"
                     --
                     "$<TARGET_FILE:bibtexconv>" "LocalURLReferences.bib"
                     "--export-to-bibtex=Updated1.bib"
                     --check-urls
                     "--store-downloads=Downloads"
                     --non-interactive
                     ::
                     "$<TARGET_FILE:bibtexconv>" "Updated1.bib"
                     "--export-to-bibtex=Updated2.bib"
                     --check-urls --only-check-new-urls
                     "--store-downloads=Downloads"
                     --non-interactive
   EXPECTED_FILES    "Updated1.bib" "Updated2.bib"
   COMPARE_BIB_FILES "Updated1.bib" "Updated2.bib"
   FILE_REGEX_CHECKS
      "Updated1.bib" "(@PAYLOAD_MD5@|@PAYLOAD_MD5_UPPER@)"
      "Updated1.bib" "application/pdf"
)

# ====== Online HTTPS URL check (excluded by -E network / -LE network) ======
ADD_CLI_TEST(
   NAME              bibtexconv-network-check-urls
   LABELS            bibtexconv network
   MAKE_DIRS         "Downloads"
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/NetworkURLReferences.bib"
                     "--export-to-bibtex=UpdatedRFC.bib"
                     --check-urls
                     "--store-downloads=Downloads"
                     --non-interactive
   EXPECTED_FILES    "UpdatedRFC.bib"
   FILE_REGEX_CHECKS "UpdatedRFC.bib" "${MD5_HEX_REGEX}"
)
