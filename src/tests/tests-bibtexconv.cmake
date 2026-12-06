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


# ====== CLI help (--help) ==================================================
ADD_CLI_TEST(
   NAME         bibtexconv-help
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" --help
   OUTPUT_REGEX "Usage:"
)

# ====== CLI help (-h) ======================================================
ADD_CLI_TEST(
   NAME         bibtexconv-help-short
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" -h
   OUTPUT_REGEX "Usage:"
)

# ====== CLI version (--version) ============================================
ADD_CLI_TEST(
   NAME         bibtexconv-version
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" --version
   STDOUT_REGEX "${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

# ====== CLI version (-v) ===================================================
ADD_CLI_TEST(
   NAME         bibtexconv-version-short
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" -v
   STDOUT_REGEX "${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

# ====== Missing CLI arguments ==============================================
ADD_CLI_TEST(
   NAME          bibtexconv-no-args
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>"
   EXPECTED_EXIT NONZERO
)

# ====== Invalid CLI option =================================================
ADD_CLI_TEST(
   NAME          bibtexconv-invalid-option
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" --definitely-invalid-option
   EXPECTED_EXIT NONZERO
)

# ====== Nonexistent BibTeX input file ======================================
ADD_CLI_TEST(
   NAME          bibtexconv-missing-input
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" nonexistent.bib --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Malformed BibTeX syntax ============================================
ADD_CLI_TEST(
   NAME          bibtexconv-broken-bibtex
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/BrokenReferences.bib" --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Malformed BibTeX (missing comma between fields) ====================
ADD_CLI_TEST(
   NAME          bibtexconv-broken-missing-comma
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/BrokenMissingComma.bib" --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Malformed BibTeX (unclosed brace) ==================================
ADD_CLI_TEST(
   NAME          bibtexconv-broken-unclosed-brace
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/BrokenUnclosedBrace.bib" --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Invalid command in interactive export script =======================
ADD_CLI_TEST(
   NAME          bibtexconv-broken-export-script
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
   INPUT_FILE    "${TESTDATA_DIR}/broken.export"
   EXPECTED_EXIT NONZERO
)

# ====== Missing cited publication key in export script =====================
ADD_CLI_TEST(
   NAME          bibtexconv-missing-cited-publication
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib" -q
   INPUT_FILE    "${EXAMPLES_DIR}/web-example1.export"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Publication 'Globecom2010' not found!"
)

# ====== Nonexistent mapping file ===========================================
ADD_CLI_TEST(
   NAME          bibtexconv-missing-mapping-file
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                 "--mapping=author-url:nonexistent-authors.list:Name:URL"
                 --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Malformed --mapping argument syntax ================================
ADD_CLI_TEST(
   NAME          bibtexconv-invalid-mapping-syntax
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                 "--mapping=malformed_mapping_without_colons"
                 --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Nonexistent key column in mapping file =============================
ADD_CLI_TEST(
   NAME          bibtexconv-invalid-mapping-column
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                 "--mapping=author-url:${EXAMPLES_DIR}/authors.list:NoSuchColumn:URL"
                 --non-interactive
   EXPECTED_EXIT NONZERO
)

# ====== Valid ISBN-10, ISBN-13 and ISSN checksums (including X) ============
ADD_CLI_TEST(
   NAME              bibtexconv-valid-isbn-issn-x
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                     "--export-to-bibtex=pass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "pass1.bib"
                     "--export-to-bibtex=pass2.bib" --non-interactive
   STDERR_NOT_REGEX  "WARNING:.*invalid IS"
   EXPECTED_FILES    "pass1.bib" "pass2.bib"
   COMPARE_BIB_FILES "pass1.bib" "pass2.bib"
   FILE_REGEX_CHECKS
      "pass1.bib" "0-8044-2957-X"
      "pass1.bib" "978-3-16-148410-0"
      "pass1.bib" "1050-124X"
)

# ====== Invalid ISBN-10 checksum warning ===================================
ADD_CLI_TEST(
   NAME         bibtexconv-invalid-isbn10
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/InvalidISBN10.bib" --non-interactive
   STDERR_REGEX "WARNING: Entry BadISBN10Entry2026 has invalid ISBN-10 in \"isbn\" section \\(isbn=0-306-40615-9@SEMICOLON@ checksum=2\\)"
)

# ====== Invalid ISBN-13 checksum warning ===================================
ADD_CLI_TEST(
   NAME         bibtexconv-invalid-isbn13
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/InvalidISBN13.bib" --non-interactive
   STDERR_REGEX "WARNING: Entry BadISBN13Entry2026 has invalid ISBN-13 in \"isbn\" section \\(isbn=978-0-306-40615-0@SEMICOLON@ checksum=7\\)"
)

# ====== Invalid ISSN checksum warning ======================================
ADD_CLI_TEST(
   NAME         bibtexconv-invalid-issn
   LABELS       bibtexconv
   COMMAND      "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/InvalidISSN.bib" --non-interactive
   STDERR_REGEX "WARNING: Entry BadISSNEntry2026 has invalid ISSN.* in \"issn\" section \\(issn=2070-1729@SEMICOLON@ checksum=1\\)"
)

# ====== Lossless BibTeX round-trip (TestReferences.bib) ====================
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

# ====== Lossless BibTeX round-trip (ExampleReferences.bib) =================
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

# ====== Lossless BibTeX round-trip (RSerPool.bib) ==========================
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

# ====== Separate BibTeX files export with prefix ===========================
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

# ====== Separate BibTeX files export with empty prefix =====================
ADD_CLI_TEST(
   NAME           bibtexconv-separate-bibtexs-empty-prefix
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                  "--export-to-separate-bibtexs=" --non-interactive
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "TestRFC5351.bib"
                  "--export-to-bibtex=TestRFC5351-rechecked.bib" --non-interactive
   EXPECTED_FILES
      "TestPaper2025.bib"
      "TestBook2024.bib"
      "TestRFC5351.bib"
      "TestRFC5351-rechecked.bib"
)

# ====== Separate IETF XML files export with prefix =========================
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

# ====== Separate IETF XML files export with empty prefix ===================
ADD_CLI_TEST(
   NAME          bibtexconv-separate-xmls-empty-prefix
   LABELS        bibtexconv
   COMMAND       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                 "--export-to-separate-xmls=" --non-interactive
   EXPECTED_FILES
      "UnicodePaper2025.xml"
      "UnicodeBook2024.xml"
      "UnicodeJournal2023.xml"
   XMLLINT_FILES
      "UnicodePaper2025.xml"
      "UnicodeBook2024.xml"
      "UnicodeJournal2023.xml"
)

# ====== Single IETF XML file export ========================================
ADD_CLI_TEST(
   NAME           bibtexconv-export-single-xml
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                  "--export-to-xml=SingleRef.xml" --non-interactive
   EXPECTED_FILES "SingleRef.xml"
   XMLLINT_FILES  "SingleRef.xml"
   XPATH_CHECKS
      "SingleRef.xml" "//*[local-name()='reference' and @anchor='SingleRFC5351']"
      "SingleRef.xml" "//*[local-name()='title']"
)

# ====== Separate IETF XML files export (ExampleReferences.bib) =============
ADD_CLI_TEST(
   NAME           bibtexconv-separate-xmls-example-references
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib"
                  "--export-to-separate-xmls=reference." --non-interactive
   EXPECTED_FILES "reference.Globecom2010.xml"
   XMLLINT_FILES  "reference.Globecom2010.xml"
)

# ====== Plain-text export script (text-example.export) =====================
ADD_CLI_TEST(
   NAME              bibtexconv-export-text
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE        "${EXAMPLES_DIR}/text-example.export"
   OUTPUT_FILE       "MyPublications.txt"
   EXPECTED_FILES    "MyPublications.txt"
   FILE_REGEX_CHECKS "MyPublications.txt" "Dreibholz"
   FILE_NOT_REGEX_CHECKS
      "MyPublications.txt" "\" ,"
)

# ====== YAML UMEGAYA export script (yaml-example.export) ===================
ADD_CLI_TEST(
   NAME              bibtexconv-export-yaml
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE        "${EXAMPLES_DIR}/yaml-example.export"
   OUTPUT_FILE       "MyPublications.yaml"
   EXPECTED_FILES    "MyPublications.yaml"
   FILE_REGEX_CHECKS
      "MyPublications.yaml" "^Reference:"
      "MyPublications.yaml" "  - Author: \".*Dreibholz"
)

# ====== Markdown export script (md-example.export) =========================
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
   FILE_NOT_REGEX_CHECKS
      "MyPublications.md" "\\(,"
      "MyPublications.md" "pages🇬🇧"
)

# ====== XHTML 1.1 export with external helper script (web-example1.export) =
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
   FILE_REGEX_CHECKS
      "MyPublications1.html" "in English"
   FILE_NOT_REGEX_CHECKS
      "MyPublications1.html" "\\(,"
      "MyPublications1.html" "pagesin "
)

# ====== XHTML 1.1 export with author mapping (web-example2.export) =========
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
   FILE_REGEX_CHECKS
      "MyPublications2.html" "in English"
   FILE_NOT_REGEX_CHECKS
      "MyPublications2.html" "\\(,"
      "MyPublications2.html" "pagesin "
)

# ====== XHTML 1.1 export for RSerPool.bib (web-rserpool.export) ============
ADD_CLI_TEST(
   NAME           bibtexconv-export-web-rserpool
   LABELS         bibtexconv
   STAGE_FILES    "${EXAMPLES_DIR}/publication-list-treeview.js"
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/RSerPool.bib"
                  "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                  --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/web-rserpool.export"
   OUTPUT_FILE    "RSerPool.html"
   EXPECTED_FILES "RSerPool.html"
   XMLLINT_FILES  "RSerPool.html"
   XPATH_CHECKS
      "RSerPool.html" "//*[local-name()='html']"
      "RSerPool.html" "//*[local-name()='a' and @href]"
   FILE_REGEX_CHECKS
      "RSerPool.html" "@NBSP@KiB, in English\\)"
   FILE_NOT_REGEX_CHECKS
      "RSerPool.html" "\\(,"
      "RSerPool.html" "pagesin "
)

# ====== OpenDocument Text XML export script (odt-example.export) ===========
ADD_CLI_TEST(
   NAME           bibtexconv-export-odt-xml
   LABELS         bibtexconv
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${EXAMPLES_DIR}/ExampleReferences.bib" --quiet
   INPUT_FILE     "${EXAMPLES_DIR}/odt-example.export"
   OUTPUT_FILE    "content.xml"
   EXPECTED_FILES "content.xml"
   XMLLINT_FILES  "content.xml"
   XPATH_CHECKS   "content.xml" "//*[local-name()='document-content']"
   FILE_NOT_REGEX_CHECKS
      "content.xml" "\\(,"
      "content.xml" "pages🇬🇧"
)

# ====== Unicode, LaTeX accents and author mappings (Text, YAML, Markdown) ==
ADD_CLI_TEST(
   NAME              bibtexconv-unicode-export-text-yaml-md
   LABELS            bibtexconv
   COMMAND           "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib" -q
   INPUT_FILE        "${EXAMPLES_DIR}/text-example.export"
   OUTPUT_FILE       "Unicode.txt"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib" -q
   INPUT_FILE_2      "${EXAMPLES_DIR}/yaml-example.export"
   OUTPUT_FILE_2     "Unicode.yaml"
   COMMAND_3         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
                     "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                     -q
   INPUT_FILE_3      "${EXAMPLES_DIR}/md-example.export"
   OUTPUT_FILE_3     "Unicode.md"
   EXPECTED_FILES    "Unicode.txt" "Unicode.yaml" "Unicode.md"
   FILE_REGEX_CHECKS
      "Unicode.txt"  "Müller"
      "Unicode.txt"  "Tüxen"
      "Unicode.txt"  "Ødegård, Søren@SEMICOLON@ Lindström, Åsa and Côté, François"
      "Unicode.txt"  "===== YEAR 2024 ====="
      "Unicode.yaml" "Müller"
      "Unicode.yaml" "Ødegård"
      "Unicode.md"   "\\[Dreibholz, Thomas\\]\\(https?://"
      "Unicode.md"   "\\[Tüxen, Michael\\]\\(https?://"
      "Unicode.md"   "Müller, Jane"
      "Unicode.md"   "Researcher, Unmapped"
      "Unicode.md"   "Ødegård, Søren@SEMICOLON@ Lindström, Åsa and Côté, François"
      "Unicode.md"   "\\(23@NBSP@pages, 🇬🇧\\)"
      "Unicode.md"   "\\(15@NBSP@pages, 🇬🇧\\)"
      "Unicode.md"   "\\(🇬🇧\\)"
   FILE_NOT_REGEX_CHECKS
      "Unicode.txt"  "\" ,"
      "Unicode.md"   "\\[Researcher"
      "Unicode.md"   "\\[Ødegård"
      "Unicode.md"   "\\(,"
      "Unicode.md"   "pages🇬🇧"
)

# ====== Unicode and author mapping fallback in XHTML 1.1 ===================
ADD_CLI_TEST(
   NAME           bibtexconv-unicode-xhtml-mapping-and-fallback
   LABELS         bibtexconv
   STAGE_FILES    "${EXAMPLES_DIR}/publication-list-treeview.js"
   CONCAT_FILES
      "CombinedReferences.bib"
      "${EXAMPLES_DIR}/ExampleReferences.bib"
      "${TESTDATA_DIR}/UnicodeAndMappingReferences.bib"
   COMMAND        "$<TARGET_FILE:bibtexconv>" "CombinedReferences.bib"
                  "--mapping=author-url:${EXAMPLES_DIR}/authors.list:Name:URL"
                  -q
   INPUT_FILE     "${EXAMPLES_DIR}/web-example2.export"
   OUTPUT_FILE    "UnicodeWeb2.html"
   EXPECTED_FILES "UnicodeWeb2.html"
   XMLLINT_FILES  "UnicodeWeb2.html"
   XPATH_CHECKS
      "UnicodeWeb2.html" "//*[local-name()='a' and contains(., 'Dreibholz')]"
      "UnicodeWeb2.html" "//*[contains(., 'Researcher')]"
      "UnicodeWeb2.html" "//*[contains(., 'Lindstr')]"
   XPATH_NOT_CHECKS
      "UnicodeWeb2.html" "//*[local-name()='a' and contains(., 'Researcher')]"
   FILE_REGEX_CHECKS
      "UnicodeWeb2.html" "\\(23@NBSP@pages, in English\\)"
      "UnicodeWeb2.html" "\\(15@NBSP@pages, in English\\)"
      "UnicodeWeb2.html" "\\(in English\\)"
   FILE_NOT_REGEX_CHECKS
      "UnicodeWeb2.html" "\\(,"
      "UnicodeWeb2.html" "pagesin "
)

# ====== Offline loopback HTTP URL check and download mirroring =============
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

# ====== Offline check verifying --only-check-new-urls skips network I/O ====
ADD_CLI_TEST(
   NAME              bibtexconv-only-check-new-urls-skips-offline
   LABELS            bibtexconv
   MAKE_DIRS         "Downloads"
   PAYLOAD_FILE      "payloads/sample-doc.txt"
   PAYLOAD_CONTENT   "Offline plain-text document payload for BibTeXConv.\n"
   COMMAND           "${PYTHON3}" "${CMAKE_CURRENT_SOURCE_DIR}/with-http-server.py"
                     "--generate-pdf=payloads/sample-valid.pdf"
                     "payloads"
                     "${TESTDATA_DIR}/MultiURLReferences.bib.in"
                     "MultiURLReferences.bib"
                     --
                     "$<TARGET_FILE:bibtexconv>" "MultiURLReferences.bib"
                     "--export-to-bibtex=Checked1.bib"
                     --check-urls
                     "--store-downloads=Downloads"
                     --non-interactive
   # Step 2 runs AFTER with-http-server.py has shut down, verifying --only-check-new-urls skips network I/O:
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "Checked1.bib"
                     "--export-to-bibtex=Checked2.bib"
                     --check-urls --only-check-new-urls
                     "--store-downloads=Downloads"
                     --non-interactive
   EXPECTED_FILES    "Checked1.bib" "Checked2.bib"
   COMPARE_BIB_FILES "Checked1.bib" "Checked2.bib"
   FILE_REGEX_CHECKS
      "Checked1.bib" "application/pdf"
      "Checked1.bib" "text/plain"
      "Checked1.bib" "(@PAYLOAD_MD5@|@PAYLOAD_MD5_UPPER@)"
      "Checked1.bib" "${MD5_HEX_REGEX}"
)

# ====== Online HTTPS URL check (excluded by -LE network) ===================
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

# ====== Multiple BibTeX input files and duplicate entry key merging ========
ADD_CLI_TEST(
   NAME   bibtexconv-multiple-input-files-and-duplicates
   LABELS bibtexconv
   WRITE_FILES
      "Part1.bib" [=[
% First input file
@Article{ UniqueFirst2024,
   author = "Alice Alpha",
   title = "First Unique Article",
   journal = "Journal A",
   year = "2024"
}
@Article{ DupSameTitle2024,
   author = "Bob Beta",
   title = "Shared Duplicate Title",
   journal = "Obsolete Journal",
   year = "2024"
}
@Article{ DupDiffTitle2024,
   author = "Carol Gamma",
   title = "Original Preserved Title",
   journal = "Old Venue",
   volume = "1",
   year = "2024"
}
]=]
      "Part2.bib" [=[
@TechReport{ DupSameTitle2024,
   author = "Bob Beta",
   title = "Shared Duplicate Title",
   institution = "Replacement Institution",
   number = "TR-2025",
   year = "2025"
}
@Article{ DupDiffTitle2024,
   author = "Carol Gamma",
   title = "Discarded New Title",
   journal = "Updated Venue",
   volume = "2",
   year = "2025"
}
@Book{ UniqueSecond2025,
   author = "Dave Delta",
   title = "Second Unique Book",
   publisher = "Delta Press",
   year = "2025"
}
]=]
   COMMAND           "$<TARGET_FILE:bibtexconv>" "Part1.bib" "Part2.bib"
                     "--export-to-bibtex=Merged1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "Merged1.bib"
                     "--export-to-bibtex=Merged2.bib" --non-interactive
   STDERR_REGEX
      "NOTE: Duplicate entry DupSameTitle2024, only keeping the latest one!"
      "NOTE: Duplicate entry DupDiffTitle2024@SEMICOLON@ keeping the old title but updating the rest!"
   EXPECTED_FILES    "Merged1.bib" "Merged2.bib"
   COMPARE_BIB_FILES "Merged1.bib" "Merged2.bib"
   FILE_REGEX_CHECKS
      "Merged1.bib" "UniqueFirst2024"
      "Merged1.bib" "@TechReport\\{ DupSameTitle2024,"
      "Merged1.bib" "Replacement Institution"
      "Merged1.bib" "Original Preserved Title"
      "Merged1.bib" "Updated Venue"
      "Merged1.bib" "UniqueSecond2025"
   FILE_NOT_REGEX_CHECKS
      "Merged1.bib" "Obsolete Journal"
      "Merged1.bib" "Old Venue"
      "Merged1.bib" "Discarded New Title"
)

# ====== Custom export file CLI option (-C / --export-to-custom) ============
ADD_CLI_TEST(
   NAME   bibtexconv-export-to-custom-cli
   LABELS bibtexconv
   WRITE_FILES
      "custom.export" [=[
echo BEGIN-CUSTOM\n
header <ENTRY>
trailer </ENTRY>\n
templatenew
template %{label}=%{year}
citeAll
export
echo END-CUSTOM\n
]=]
   COMMAND          "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                    "--export-to-custom=CustomBatch.txt" --non-interactive
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                    -C "CustomInteractive.txt" -q
   INPUT_FILE_2     "custom.export"
   COMMAND_3        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                    -C "missing_subdir/CustomFail.txt" --non-interactive
   EXPECTED_EXIT_3  NONZERO
   STDOUT_NOT_REGEX "."
   STDERR_REGEX     "ERROR: Unable to create custom export file"
   EXPECTED_FILES   "CustomBatch.txt" "CustomInteractive.txt"
   FILE_REGEX_CHECKS
      "CustomBatch.txt"       "\\[TestPaper2025\\] TestPaper2025"
      "CustomInteractive.txt" "^BEGIN-CUSTOM"
      "CustomInteractive.txt" "<ENTRY>TestPaper2025=2025</ENTRY>"
      "CustomInteractive.txt" "END-CUSTOM"
)

# ====== BibTeX URL command (-a) and ISBN/ISSN note options (-i / -I) =======
ADD_CLI_TEST(
   NAME   bibtexconv-bibtex-url-and-isbn-issn-notes
   LABELS bibtexconv
   WRITE_FILES
      "NotesInput.bib" [=[
@Book{ BookISBN2025,
   author = "Alice Author",
   title = "Book With Old ISBN Note",
   publisher = "Test Press",
   year = "2025",
   isbn = "978-3-16-148410-0",
   note = "ISBN 0-00-000000-0 stale note",
   url = "https://example.org/my%20book.pdf"
}
@Article{ ArticleISSN2025,
   author = "Bob Writer",
   title = "Article With Old ISSN Note",
   journal = "Journal of Tests",
   year = "2025",
   issn = "2070-1721",
   note = "{ISSN} 0000-0000 stale note"
}
@Misc{ RegularNote2025,
   author = "Carol Keeper",
   title = "Entry With Regular Note",
   year = "2025",
   note = "Regular note kept intact"
}
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "NotesInput.bib"
                  -a -i "--export-to-bibtex=UrlAndSkipped.bib" --non-interactive
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "NotesInput.bib"
                  -I "--export-to-bibtex=AddedNotes.bib" --non-interactive
   COMMAND_3      "$<TARGET_FILE:bibtexconv>" "AddedNotes.bib"
                  -i "--export-to-bibtex=RestrippedNotes.bib" --non-interactive
   EXPECTED_FILES "UrlAndSkipped.bib" "AddedNotes.bib" "RestrippedNotes.bib"
   FILE_REGEX_CHECKS
      "UrlAndSkipped.bib"   "url = \"\\\\url\\{https://example\\.org/my\\\\%20book\\.pdf\\}\""
      "UrlAndSkipped.bib"   "Regular note kept intact"
      "AddedNotes.bib"      "note = \"\\{ISBN\\} 978-3-16-148410-0\""
      "AddedNotes.bib"      "note = \"\\{ISSN\\} 2070-1721\""
      "AddedNotes.bib"      "Regular note kept intact"
      "RestrippedNotes.bib" "Regular note kept intact"
   FILE_NOT_REGEX_CHECKS
      "UrlAndSkipped.bib"   "stale note"
      "AddedNotes.bib"      "stale note"
      "RestrippedNotes.bib" "note = \"\\{IS"
)

# ====== CLI formatting (--nbsp, --linebreak) and --quiet options ===========
ADD_CLI_TEST(
   NAME   bibtexconv-cli-nbsp-linebreak-and-quiet
   LABELS bibtexconv
   WRITE_FILES
      "Formatting.bib" [=[
@Article{ Formatting2025,
   author = "Jane Doe",
   title = "Alpha~Beta
Gamma",
   journal = "Test Journal",
   year = "2025"
}
]=]
      "fmt1.export" [=[
templatenew
template %{title}\n
citeAll
export
]=]
      "fmt2.export" [=[
templatenew
template %{title}\n
citeAll
export
nbsp [NB]
linebreak [LB]
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "Formatting.bib"
                  "--nbsp=_" "--linebreak=<BR>" -q
                  -C "QuietOut.txt"
   INPUT_FILE     "fmt1.export"
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "Formatting.bib"
                  "--nbsp=" -C "InteractiveOverride.txt"
   INPUT_FILE_2   "fmt2.export"
   EXPECTED_FILES "QuietOut.txt" "InteractiveOverride.txt"
   STDERR_REGEX
      "Got 1 publications from BibTeX file\\."
      "Done\\. 0 errors have occurred\\."
   FILE_REGEX_CHECKS
      "QuietOut.txt"            "^Alpha_Beta<BR>Gamma"
      "InteractiveOverride.txt" "Alpha~Beta"
      "InteractiveOverride.txt" "Alpha\\[NB\\]Beta\\[LB\\]Gamma"
)

# ====== Mapping table comments, quotes, overrides and column errors ========
ADD_CLI_TEST(
   NAME   bibtexconv-mapping-edge-cases
   LABELS bibtexconv
   WRITE_FILES
      "authors1.map" [=[
   ID   Name   URL   Department
   # Indented comment line
# Standard comment line

   1   "Jane Marie Doe"   "https://example.org/old-jane"   "Old Dept"
   2   "Thomas Dreibholz" "https://example.org/dreibh"     "SimulaMet"
   3   "EmptyTarget"      ""                               "None"
]=]
      "authors2.map" [=[
Name	URL
"Jane Marie Doe"	"https://example.org/new-jane"
"Madonna"	"https://example.org/madonna"
]=]
      "empty.map" "@EMPTY@"
      "map.export" [=[
nbsp \x26nbsp@SEMICOLON@
templatenew
template %{begin-author-loop}[<a href="([%{author-given-name}~]%{author-family-name}%{map:auth})">%{author-family-name}</a>|PLAIN:%{author-family-name}]\n%{end-author-loop}
cite software
cite SoftVer+2025
export
]=]
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                   "-m" "auth:authors1.map:Name:URL"
                   "-m" "auth:authors2.map:Name:URL"
                   -q -C "Mapped.txt"
   INPUT_FILE      "map.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                   "-m" "auth:empty.map:Name:URL" --non-interactive
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/TestReferences.bib"
                   "-m" "auth:authors2.map:Name:MissingValueCol" --non-interactive
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Key column Name not found in mapping file empty\\.map!"
      "ERROR: Value column MissingValueCol not found in mapping file authors2\\.map!"
   EXPECTED_FILES  "Mapped.txt"
   FILE_REGEX_CHECKS
      "Mapped.txt" "<a href=\"https://example\\.org/new-jane\">Doe</a>"
      "Mapped.txt" "<a href=\"https://example\\.org/madonna\">Madonna</a>"
      "Mapped.txt" "<a href=\"https://example\\.org/dreibh\">Dreibholz</a>"
      "Mapped.txt" "PLAIN:SimulaMet"
   FILE_NOT_REGEX_CHECKS
      "Mapped.txt" "old-jane"
)

# ====== Lexer entry keywords as fields, comments and XML URL escaping ======
ADD_CLI_TEST(
   NAME              bibtexconv-lexer-entry-types-comments-and-escapes
   LABELS            bibtexconv
   WRITE_FILES
      "EofComment.bib" "@Misc{ EofEntry2025, author = \"Alice\", title = \"EOF Test\", year = \"2025\" }\n% EOF comment without newline"
   COMMAND           "$<TARGET_FILE:bibtexconv>"
                     "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                     "EofComment.bib"
                     "--export-to-bibtex=EdgePass1.bib"
                     "--export-to-separate-xmls=edge-ref."
                     --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "EdgePass1.bib"
                     "--export-to-bibtex=EdgePass2.bib"
                     --non-interactive
   STDERR_NOT_REGEX  "WARNING:"
   EXPECTED_FILES
      "EdgePass1.bib"
      "EdgePass2.bib"
      "edge-ref.SoftVer+2025.xml"
      "edge-ref.dataset.xml"
      "edge-ref.ConfLeap2024.xml"
   COMPARE_BIB_FILES "EdgePass1.bib" "EdgePass2.bib"
   XMLLINT_FILES
      "edge-ref.SoftVer+2025.xml"
      "edge-ref.dataset.xml"
      "edge-ref.ConfLeap2024.xml"
   XPATH_CHECKS
      "edge-ref.SoftVer+2025.xml" "//*[local-name()='reference' and @anchor='SoftVer2025' and contains(@target, 'isnumber=67890')]"
      "edge-ref.SoftVer+2025.xml" "//*[local-name()='format' and @type='PDF' and @octets='2048']"
      "edge-ref.ConfLeap2024.xml" "//*[local-name()='date' and @day='29' and @month='February' and @year='2024']"
   FILE_REGEX_CHECKS
      "EdgePass1.bib" "@Software\\{ software,"
      "EdgePass1.bib" "software = \"bibtexconv\""
      "EdgePass1.bib" "data = \"metadata-value\""
      "EdgePass1.bib" "howpublished = \"Open Science Archive~\\(OSA\\)\""
      "EdgePass1.bib" "booktitle = \"\\{Proceedings of LeapConf~\\(LC\\)\\}\""
      "EdgePass1.bib" "@InProceedings\\{ ConfLeap2024,"
      "EdgePass1.bib" "EofEntry2025"
   FILE_NOT_REGEX_CHECKS
      "EdgePass1.bib" "removeme"
      "EdgePass1.bib" "abstract = \"\\{\\}\""
)

# ====== Lexer errors on unterminated strings and unexpected characters =====
ADD_CLI_TEST(
   NAME   bibtexconv-lexer-unterminated-string-and-bad-char
   LABELS bibtexconv
   WRITE_FILES
      "BadQuote.bib" "% Comment 1\n% Comment 2\n@Article{ BadQuote2026,\n   author = \"Jane Doe\",\n   title = \"Unterminated string"
      "BadBrace.bib" "@Article{ BadBrace2026,\n   author = {Jane Doe},\n   title = {Unterminated {brace}"
      "BadChar.bib"  "$unexpected$\n"
   COMMAND          "$<TARGET_FILE:bibtexconv>" "BadQuote.bib" --non-interactive
   EXPECTED_EXIT    NONZERO
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "BadBrace.bib" --non-interactive
   EXPECTED_EXIT_2  NONZERO
   COMMAND_3        "$<TARGET_FILE:bibtexconv>" "BadChar.bib" --non-interactive
   EXPECTED_EXIT_3  NONZERO
   STDOUT_NOT_REGEX "."
   STDERR_REGEX
      "ERROR in line 5: unterminated quoted string"
      "ERROR in line 3: unterminated braced string"
      "ERROR in line 1:"
)

# ====== Warnings for missing required fields and duplicate sections ========
ADD_CLI_TEST(
   NAME   bibtexconv-entry-field-warnings
   LABELS bibtexconv
   WRITE_FILES
      "Warnings.bib" [=[
@Article{ MissingJournalAndAuthor2025,
   title = "No Author or Journal",
   year = "2025",
   year = "2026"
}
@Book{ MissingPublisher2025,
   author = "Alice",
   title = "No Publisher",
   year = "2025"
}
@InProceedings{ MissingBooktitle2025,
   author = "Bob",
   title = "No Booktitle",
   year = "2025"
}
@TechReport{ MissingInstitution2025,
   author = "Carol",
   title = "No Institution",
   year = "2025"
}
@Online{ MissingURL2025,
   author = "Dave",
   title = "No URL",
   year = "2025"
}
]=]
   COMMAND      "$<TARGET_FILE:bibtexconv>" "Warnings.bib" --non-interactive -q
   STDERR_REGEX
      "WARNING: Entry MissingJournalAndAuthor2025 has no \"author\" section!"
      "WARNING: Entry MissingJournalAndAuthor2025 has 2 \"year\" sections!"
      "WARNING: Entry MissingJournalAndAuthor2025 has no \"journal\" section!"
      "WARNING: Entry MissingPublisher2025 has no \"publisher\" section!"
      "WARNING: Entry MissingBooktitle2025 has no \"booktitle\" section!"
      "WARNING: Entry MissingInstitution2025 has no \"institution\" section!"
      "WARNING: Entry MissingURL2025 has no \"url\" section!"
   STDERR_NOT_REGEX
      "Entry MissingJournalAndAuthor2025 has no \"author\" section!(.|\n)*Entry MissingJournalAndAuthor2025 has no \"author\" section!"
)

# ====== Interactive cite anchors, custom-1..9 placeholders and clear =======
ADD_CLI_TEST(
   NAME   bibtexconv-script-cite-anchors-custom-and-clear
   LABELS bibtexconv
   WRITE_FILES
      "cite.export" [=[
xmlStyle
echo <items>\n
templatenew
template <item anchor="%{anchor}" key="%{label}">[c1=%{custom-1}][ raw1=<!\[CDATA\[%{custom-1-as-is}\]\]>][ c9=%{custom-9}][ raw9=%{custom-9-as-is}]</item>\n
cite 1
cite software
export
clear
cite SoftVer+2025 CustomAnchor "A&B" c2 c3 c4 c5 c6 c7 c8 "<b>9</b>"
export
echo </items>\n
]=]
      "dupcite.export" [=[
cite 1
cite 1
export
]=]
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                   -q -C "CiteOut.xml"
   INPUT_FILE      "cite.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_2    "dupcite.export"
   EXPECTED_EXIT_2 NONZERO
   STDERR_REGEX    "ERROR: Publication '1' has already been added!"
   EXPECTED_FILES  "CiteOut.xml"
   XMLLINT_FILES   "CiteOut.xml"
   XPATH_CHECKS
      "CiteOut.xml" "//item[@anchor='0' and @key='1']"
      "CiteOut.xml" "//item[@anchor='1' and @key='software']"
      "CiteOut.xml" "//item[@anchor='CustomAnchor' and @key='SoftVer+2025']/b[text()='9']"
   FILE_REGEX_CHECKS
      "CiteOut.xml" "c1=A@AMP@amp@SEMICOLON@B raw1=<!\\[CDATA\\[A&B\\]\\]>"
      "CiteOut.xml" "c9=@AMP@lt@SEMICOLON@b@AMP@gt@SEMICOLON@9@AMP@lt@SEMICOLON@/b@AMP@gt@SEMICOLON@ raw9=<b>9</b>"
)

# ====== Export naming templates (%n, %N, %%) and include recursion =========
ADD_CLI_TEST(
   NAME   bibtexconv-script-naming-templates-and-include
   LABELS bibtexconv
   WRITE_FILES
      "main.export" [=[
templatenew
template %{name}:%{label}\n
cite software
cite dataset
export Ref-%03n/%N-100%%
include nested.export
]=]
      "nested.export" [=[
export Sub-%n-Total-%02N
]=]
      "missing-inc.export" "include does-not-exist.export\n"
      "loop-inc.export"    "include loop-inc.export\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                   -q -C "NamingOut.txt"
   INPUT_FILE      "main.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_2    "missing-inc.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_3    "loop-inc.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Unable to open include file 'does-not-exist\\.export'!"
      "ERROR: Include file nesting level limit reached!"
   EXPECTED_FILES  "NamingOut.txt"
   FILE_REGEX_CHECKS
      "NamingOut.txt" "Ref-001/1-100%:software"
      "NamingOut.txt" "Ref-002/2-100%:dataset"
      "NamingOut.txt" "Sub-1-Total-03:software"
      "NamingOut.txt" "Sub-2-Total-04:dataset"
)

# ====== Custom monthNames, multi-key sort and script EOF without newline ===
ADD_CLI_TEST(
   NAME   bibtexconv-script-monthnames-sort-and-eof-no-newline
   LABELS bibtexconv
   WRITE_FILES
      "sort.export" "monthNames M1 Fev M3 M4 M5 M6 JulM7 M8 SepM9 M10 M11 M12\ntemplate+ IGNORED\ntemplate %{label}:%{year}-%{month-name}-%{month-number}\\n\ncite CodeFrag2023\ncite ConfLeap2024\ncite software\nsort year/D month/ascending day/A\nexport"
      "badmonths.export" "monthNames Jan Feb Mar\n"
      "badsort.export"   "citeAll\nsort year/sideways\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                   -q -C "SortedOut.txt"
   INPUT_FILE      "sort.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_2    "badmonths.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_3    "badsort.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Expected 12 month names in monthNames!"
      "ERROR: Bad sorting order 'sideways' for key 'year'!"
   EXPECTED_FILES  "SortedOut.txt"
   FILE_REGEX_CHECKS
      "SortedOut.txt" "software:2025-SepM9-9\nConfLeap2024:2024-Fev-2\nCodeFrag2023:2023-JulM7-7"
   FILE_NOT_REGEX_CHECKS
      "SortedOut.txt" "IGNORED"
)

# ====== Template conditionals, loops, subdivisions, units and exec =========
ADD_CLI_TEST(
   NAME   bibtexconv-template-conditionals-loops-subdivisions-and-units
   LABELS bibtexconv
   WRITE_FILES
      "NoAuthor.bib" [=[
@Misc{ NoAuthor2023,
   title = "Authorless Item",
   year = "2023"
}
]=]
      "tpl.export" [=[
templatenew
template+ [%{begin-subdivision-year}==Y:%{year}==\n]
template+ [%{begin-subdivision-month}--M:%{year}-%{month-number}--\n]
template+ [%{begin-subdivision-day}..D:%{year}-%{month-number}-%{day}..\n]
template+ ID=%{html-label}\|CLS=%{class}
template+ \|CMP=[%{year}%{is?2025}EQ25|NE25],[%{year}%{is-not?2025}NOT25|IS25],[%{year}%{is-less-than?2025}LT25],[%{year}%{is-less-than-or-equal?2024}LE24],[%{year}%{is-greater-than?2024}GT24],[%{year}%{is-greater-than-or-equal?2025}GE25]
template+ \|[DROP:(%{no_such_field}|%{also_missing})][KEEP:(%{no_such_field}|%{year})]
template+ \|A1=[%a[%{is-first-author?}1:][%{is-not-first-author?}+][%{author-initials}/][%{author-given-name}/]%{author-family-name}[%{is-not-last-author?}@SEMICOLON@][%{is-last-author?}! ]%A|NOAUTH]
template+ \|A2=[%{begin-author-loop}%{author-family-name},%{end-author-loop}|NONE]
template+ \|[PUB=%{$}][\|ISBN=%{isbn}][\|ISSN=%{issn}]
template+ \|[LANG=%{xml-language}/CL=%{content-language}]
template+ \|[TYPE=%{url.type}\|SZ=%{url.size.b}B/%{url.size.KiB}K/%{url.size.MiB}M/%{url.size.GiB}G\|DL=%{download-file-name}]
template+ \|[EXEC=[printf Exec_%{year}%{exec}]]\n
template+ [%{within-subdivision-year}::WITHIN-Y:%{label}::\n]
template+ [%{end-subdivision-day}..END-D:%{year}-%{month-number}-%{day}..\n]
template+ [%{end-subdivision-month}--END-M:%{year}-%{month-number}--\n]
template+ [%{end-subdivision-year}==END-Y:%{year}==\n]
cite software
cite SoftVer+2025
cite dataset
cite online
cite ConfLeap2024
cite NoAuthor2023
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>"
                  "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                  "NoAuthor.bib"
                  -D "Downloads" -q -C "TemplateRich.txt"
   INPUT_FILE     "tpl.export"
   EXPECTED_FILES "TemplateRich.txt"
   FILE_REGEX_CHECKS
      "TemplateRich.txt" "==Y:2025==\n--M:2025-9--\n\\.\\.D:2025-9-10\\.\\."
      "TemplateRich.txt" "ID=software\\|CLS=Software\\|CMP=EQ25,IS25,,,GT24,GE25\\|KEEP:2025"
      "TemplateRich.txt" "A1=1:SimulaMet@SEMICOLON@\\+J\\..*/Jane Marie/Doe@SEMICOLON@\\+Madonna! \\|A2=SimulaMet,Doe,Madonna,"
      "TemplateRich.txt" "ID=SoftVer_2025\\|CLS=SoftwareVersion"
      "TemplateRich.txt" "PUB=SimulaMet Press\\|ISBN=ISBN 978-3-16-148410-0\\|LANG=de/CL=chinese\\|TYPE=PDF\\|SZ=2048B/2K/1M/1G\\|DL=Downloads/SoftVer\\+2025\\.pdf"
      "TemplateRich.txt" "\\.\\.END-D:2025-9-10\\.\\.\n--END-M:2025-9--\n==END-Y:2025==\n==Y:2024==\n--M:2024-9--"
      "TemplateRich.txt" "ID=dataset\\|CLS=Dataset\\|CMP=NE25,NOT25,LT25,LE24,,"
      "TemplateRich.txt" "ISSN=ISSN 2070-1721\\|LANG=nb-NO/CL=norsk\\|TYPE=SVG"
      "TemplateRich.txt" "LANG=en/CL=english\\|TYPE=HTML"
      "TemplateRich.txt" "::WITHIN-Y:online::"
      "TemplateRich.txt" "ID=NoAuthor2023\\|CLS=Misc.*\\|A1=NOAUTH\\|A2=NONE"
      "TemplateRich.txt" "EXEC=Exec_2025"
   FILE_NOT_REGEX_CHECKS
      "TemplateRich.txt" "DROP:"
)

# ====== Template syntax errors and failing %{exec} command =================
ADD_CLI_TEST(
   NAME   bibtexconv-template-syntax-and-exec-errors
   LABELS bibtexconv
   WRITE_FILES
      "unclosed.export" "templatenew\ntemplate %{title\nciteAll\nexport\n"
      "badclose.export" "templatenew\ntemplate ]\nciteAll\nexport\n"
      "badexec.export"  "templatenew\ntemplate [false%{exec}]\nciteAll\nexport\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE      "unclosed.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "badclose.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_3    "badexec.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Missing '\\}' in custom printing template!"
      "ERROR: Unexpected '\\]' in custom printing template!"
      "Run of false failed with code "
)

# ====== Invalid naming template, missing mapping and unknown size unit =====
ADD_CLI_TEST(
   NAME   bibtexconv-template-bad-naming-mapping-and-unit-errors
   LABELS bibtexconv
   WRITE_FILES
      "badname.export" "templatenew\ntemplate %{name}\nciteAll\nexport %z\n"
      "badmap.export"  "templatenew\ntemplate [%{year}%{map:missing_map}]\nciteAll\nexport\n"
      "badunit.export" "templatenew\ntemplate %{url.size.tib}\ncite SoftVer+2025\nexport\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE      "badname.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "badmap.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib" -q
   INPUT_FILE_3    "badunit.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Bad naming template \"%z\"!"
      "ERROR: Mapping \"missing_map\" does not exist!"
      "ERROR: Unexpected unit 'tib' for url\\.size\\.UNIT!"
)

# ====== UTF-8 vs. XML escaping, backslash escapes and LaTeX symbols ========
ADD_CLI_TEST(
   NAME   bibtexconv-xml-and-utf8-escaping
   LABELS bibtexconv
   WRITE_FILES
      "utf8.export" [=[
utf8Style
templatenew
template %{label}: %{title}[ \| %{note}] <<END>>\n
cite dataset
cite 1
export
]=]
      "xml.export" [=[
xmlStyle
echo <?xml version="1.0" encoding="UTF-8"?>\n<entries>\n
templatenew
template <entry id="%{label}"><title>%{title}</title>[<note>%{note}</note>]</entry>\n
cite dataset
cite 1
export
echo </entries>\n
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                  -q -C "EscapedUTF8.txt"
   INPUT_FILE     "utf8.export"
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/EdgeCaseReferences.bib"
                  -q -C "EscapedXML.xml"
   INPUT_FILE_2   "xml.export"
   EXPECTED_FILES "EscapedUTF8.txt" "EscapedXML.xml"
   XMLLINT_FILES  "EscapedXML.xml"
   XPATH_CHECKS
      "EscapedXML.xml" "//entry[@id='dataset']/title"
      "EscapedXML.xml" "//entry[@id='1']/note"
   FILE_REGEX_CHECKS
      "EscapedUTF8.txt" "dataset: Measurements & <Telemetry> \"Dataset\" '2024' – #1 \\\\xspace A <<END>>"
      "EscapedUTF8.txt" "1: Entry With Numeric Key One \\| Braces { and } and Ampersand & and Backslash \\\\ <<END>>"
      "EscapedXML.xml"  "Measurements @AMP@amp@SEMICOLON@ @AMP@lt@SEMICOLON@Telemetry@AMP@gt@SEMICOLON@ @AMP@quot@SEMICOLON@Dataset@AMP@quot@SEMICOLON@ (@AMP@apos@SEMICOLON@|')2024(@AMP@apos@SEMICOLON@|') – #1 \\\\xspace A"
      "EscapedXML.xml"  "<note>Braces { and } and Ampersand @AMP@amp@SEMICOLON@ and Backslash \\\\</note>"
   FILE_NOT_REGEX_CHECKS
      "EscapedXML.xml"  "@AMP@amp@SEMICOLON@(lt|gt|quot|apos)@SEMICOLON@"
)

# ====== Offline URL check (-w HTML ignore, HTML->PDF, 0-byte and errors) ===
ADD_CLI_TEST(
   NAME   bibtexconv-check-urls-html-updates-and-errors
   LABELS bibtexconv
   WRITE_FILES
      "payloads/dynamic.html" "<!DOCTYPE html>\n<html><body>Updated dynamic HTML page</body></html>\n"
      "payloads/upgraded.pdf" "%PDF-1.4\n%Upgraded PDF document\n%%EOF\n"
      "payloads/empty.bin"    "@EMPTY@"
      "UrlUpdates.bib" [=[
@Online{ DynamicHTML2025,
   author = "Alice Web",
   title = "Dynamic HTML Page",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/dynamic.html",
   url.mime = "text/html",
   url.size = "10",
   url.md5 = "00000000000000000000000000000000"
}
@Online{ HtmlToPdf2025,
   author = "Bob Author",
   title = "HTML Redirected To PDF",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/upgraded.pdf",
   url.mime = "text/html",
   url.size = "10",
   url.md5 = "11111111111111111111111111111111"
}
]=]
      "BadUrls.bib" [=[
@Online{ EmptyPayload2025,
   author = "Carol Zero",
   title = "Zero Byte URL",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/empty.bin"
}
@Online{ MissingPayload2025,
   author = "Dave Missing",
   title = "Missing Local File URL",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/does-not-exist.pdf"
}
]=]
   COMMAND         "$<TARGET_FILE:bibtexconv>" "UrlUpdates.bib"
                   --check-urls --ignore-updates-for-html --non-interactive
                   "--export-to-bibtex=UrlUpdated1.bib"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "UrlUpdated1.bib"
                   --check-urls --only-check-new-urls --non-interactive
                   "--export-to-bibtex=UrlUpdated2.bib"
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "BadUrls.bib"
                   --check-urls --non-interactive
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "setting url\\.md5=\"ignore\""
      "NOTE: change from HTML to PDF -> just updating entry"
      "Skipping URL of DynamicHTML2025 \\(not a new entry\\)\\."
      "FAILED file://.*empty\\.bin: size is zero!"
      "FAILED file://.*does-not-exist\\.pdf:"
   EXPECTED_FILES    "UrlUpdated1.bib" "UrlUpdated2.bib"
   COMPARE_BIB_FILES "UrlUpdated1.bib" "UrlUpdated2.bib"
   FILE_REGEX_CHECKS
      "UrlUpdated1.bib" "url\\.md5 = \"ignore\""
      "UrlUpdated1.bib" "url\\.mime = \"application/pdf\""
)
