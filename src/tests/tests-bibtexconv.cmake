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

# ====== All remaining entry types, Unicode keys, nested quotes and CRLF ====
ADD_CLI_TEST(
   NAME   bibtexconv-all-entry-types-unicode-keys-and-crlf
   LABELS bibtexconv
   WRITE_FILES
      "AllTypes.bib" "@aRtIcLe{ Key:2025/01+a_b-c.1,\r\n   author = \"Alice Smith\",\r\n   title = \"A {Nested \\\"Quote\\\" and {Inner \"Quotes\"}} Test\",\r\n   journal = \"Journal of Parsing (JoP) Series (S)\",\r\n   year = 2025,\r\n}\r\n@Booklet{ Ångström2025,\r\n   author = \"Anders Ångström\",\r\n   title = \"Spectroscopy Booklet\",\r\n   howpublished = \"Distributed Booklet\",\r\n   year = \"2025\",\r\n}\r\n@InBook{ Иванов2025,\r\n   author = \"Иван Иванов\",\r\n   title = \"Chapter in Book\",\r\n   booktitle = \"Collected Chapters\",\r\n   chapter = \"3\",\r\n   pages = \"45--60\",\r\n   publisher = \"Science Press\",\r\n   year = \"2025\"\r\n}\r\n@InCollection{ Αθήνα2025,\r\n   author = \"Nikos Papadopoulos\",\r\n   title = \"Invited Collection Paper\",\r\n   booktitle = \"Essays on Networks\",\r\n   publisher = \"Academic House\",\r\n   year = \"2025\"\r\n}\r\n@Manual{ 東京2025,\r\n   author = \"Taro Yamada\",\r\n   title = \"Reference Manual\",\r\n   organization = \"Tokyo Lab\",\r\n   address = \"Tokyo\",\r\n   year = \"2025\"\r\n}\r\n@MastersThesis{ Masters2025,\r\n   author = \"Maria Student\",\r\n   title = \"Master Thesis on SCTP\",\r\n   school = \"University of Oslo\",\r\n   year = \"2025\"\r\n}\r\n@PhDThesis{ PhD2025,\r\n   author = \"Paul Scholar\",\r\n   title = \"Doctoral Dissertation\",\r\n   school = \"SimulaMet\",\r\n   year = \"2025\"\r\n}\r\n@Proceedings{ Proc2025,\r\n   author = \"Conference Committee\",\r\n   editor = \"Jane Editor\",\r\n   title = \"Proceedings of NetConf\",\r\n   publisher = \"IEEE\",\r\n   year = \"2025\"\r\n}\r\n@Unpublished{ Unpub2025,\r\n   author = \"Uma Draft\",\r\n   title = \"Manuscript in Preparation\",\r\n   note = \"Preprint draft\",\r\n   year = \"2025\"\r\n}\r\n"
   COMMAND           "$<TARGET_FILE:bibtexconv>" "AllTypes.bib"
                     "--export-to-bibtex=TypesPass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "TypesPass1.bib"
                     "--export-to-bibtex=TypesPass2.bib" --non-interactive
   EXPECTED_FILES    "TypesPass1.bib" "TypesPass2.bib"
   COMPARE_BIB_FILES "TypesPass1.bib" "TypesPass2.bib"
   FILE_REGEX_CHECKS
      "TypesPass1.bib" "@Article\\{ Key:2025/01\\+a_b-c\\.1,"
      "TypesPass1.bib" "Inner \"Quotes\""
      "TypesPass1.bib" "Journal of Parsing~\\(JoP\\) Series~\\(S\\)"
      "TypesPass1.bib" "@Booklet\\{ Ångström2025,"
      "TypesPass1.bib" "@InBook\\{ Иванов2025,"
      "TypesPass1.bib" "@InCollection\\{ Αθήνα2025,"
      "TypesPass1.bib" "@Manual\\{ 東京2025,"
      "TypesPass1.bib" "@MastersThesis\\{ Masters2025,"
      "TypesPass1.bib" "@PhDThesis\\{ PhD2025,"
      "TypesPass1.bib" "@Proceedings\\{ Proc2025,"
      "TypesPass1.bib" "@Unpublished\\{ Unpub2025,"
)

# ====== Unknown BibTeX entry type and stray '@' at EOF =====================
ADD_CLI_TEST(
   NAME   bibtexconv-unknown-entry-type-and-eof-at
   LABELS bibtexconv
   WRITE_FILES
      "UnknownType.bib" "@BogusEntry{ Bogus2025,\n   author = \"Alice\",\n   title = \"Bad Type\",\n   year = \"2025\"\n}\n"
      "TrailingAt.bib"  "@Misc{ Ok2025, author = \"Alice\", title = \"OK\", year = \"2025\" }\n@"
   COMMAND          "$<TARGET_FILE:bibtexconv>" "UnknownType.bib" --non-interactive
   EXPECTED_EXIT    NONZERO
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "TrailingAt.bib" --non-interactive
   EXPECTED_EXIT_2  NONZERO
   STDOUT_NOT_REGEX "."
   STDERR_REGEX
      "ERROR in line 1:"
      "ERROR in line 2:"
)

# ====== Author name splitting formats and 1/2/3/4-byte UTF-8 initials ======
ADD_CLI_TEST(
   NAME   bibtexconv-unify-authors-and-utf8-initials
   LABELS bibtexconv
   WRITE_FILES
      "Authors.bib" [=[
@Misc{ AuthorForms2025,
   author = "van der Waal, Johannes Diderik and Doe, J. M. and John M. Smith and Aristotle and {Internet Engineering Task Force (IETF)}",
   title = "Author Splitting Forms",
   year = "2025"
}
@Misc{ UTF8Initials2025,
   author = "Åsa Lindström and 太郎 山田 and 𝕏avier Math",
   title = "Multi-Byte UTF-8 Initials",
   year = "2025"
}
]=]
      "authors.export" [=[
templatenew
template %a[%{author-initials}|NOINIT]/[%{author-given-name}|NOGIVEN]/%{author-family-name}\n%A
citeAll
export
]=]
   COMMAND           "$<TARGET_FILE:bibtexconv>" "Authors.bib"
                     "--export-to-bibtex=Authors1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "Authors1.bib"
                     "--export-to-bibtex=Authors2.bib" --non-interactive
   COMMAND_3         "$<TARGET_FILE:bibtexconv>" "Authors.bib"
                     -q -C "AuthorsCustom.txt"
   INPUT_FILE_3      "authors.export"
   STDERR_NOT_REGEX  "WARNING:"
   EXPECTED_FILES    "Authors1.bib" "Authors2.bib" "AuthorsCustom.txt"
   COMPARE_BIB_FILES "Authors1.bib" "Authors2.bib"
   FILE_REGEX_CHECKS
      "Authors1.bib"      "Johannes Diderik van der Waal and J\\.~M\\.~Doe and John~M\\. Smith and Aristotle and \\{Internet Engineering Task Force \\(IETF\\)\\}"
      "AuthorsCustom.txt" "J\\. D\\./Johannes Diderik/van der Waal"
      "AuthorsCustom.txt" "J\\. M\\./J\\. M\\./Doe"
      "AuthorsCustom.txt" "J\\. M\\./John M\\./Smith"
      "AuthorsCustom.txt" "NOINIT/NOGIVEN/Aristotle"
      "AuthorsCustom.txt" "NOINIT/NOGIVEN/Internet Engineering Task Force \\(IETF\\)"
      "AuthorsCustom.txt" "Å\\./Åsa/Lindström"
      "AuthorsCustom.txt" "太\\./太郎/山田"
      "AuthorsCustom.txt" "𝕏\\./𝕏avier/Math"
)

# ====== ISBN/ISSN UTF-8 dashes, lowercase 'x', zero checksums and errors ===
ADD_CLI_TEST(
   NAME   bibtexconv-unify-isbn-issn-edge-cases
   LABELS bibtexconv
   WRITE_FILES
      "ValidCodes.bib" [=[
@Book{ ValidEnDashLowerX2025,
   author = "Alice",
   title = "UTF-8 En-Dash and Lowercase X",
   publisher = "Test Press",
   year = "2025",
   isbn = "0–8044–2957–x",
   issn = "1050–124x"
}
@Book{ ValidZeroChecksum2025,
   author = "Bob",
   title = "Zero Check Digit Codes",
   publisher = "Test Press",
   year = "2025",
   isbn = "0-321-14653-0",
   issn = "0002-9890"
}
]=]
      "InvalidCodes.bib" [=[
@Misc{ BadISBNMidX2025,
   author = "Alice",
   title = "X in Middle of ISBN",
   year = "2025",
   isbn = "0-8044-X957-0"
}
@Misc{ BadISBNLength2025,
   author = "Bob",
   title = "Short ISBN",
   year = "2025",
   isbn = "123-456"
}
@Misc{ BadISSNChar2025,
   author = "Carol",
   title = "Invalid Character in ISSN",
   year = "2025",
   issn = "1234-567A"
}
@Misc{ BadISSNLength2025,
   author = "Dave",
   title = "Short ISSN",
   year = "2025",
   issn = "1234-56"
}
]=]
   COMMAND          "$<TARGET_FILE:bibtexconv>" "ValidCodes.bib"
                    "--export-to-bibtex=ValidCodesOut.bib" --non-interactive
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "InvalidCodes.bib" --non-interactive
   STDERR_NOT_REGEX "WARNING: Entry Valid"
   STDERR_REGEX
      "WARNING: Entry BadISBNMidX2025 has invalid characters in \"isbn\" section \\(isbn=0-8044-X957-0\\)!"
      "WARNING: Entry BadISBNLength2025 has no ISBN-10 or ISBN-13 in \"isbn\" section \\(isbn=123-456 -> 123456\\)"
      "WARNING: Entry BadISSNChar2025 has invalid characters in \"issn\" section \\(issn=1234-567A\\)!"
      "WARNING: Entry BadISSNLength2025 has no ISSN in \"issn\" section \\(issn=1234-56 -> 123456\\)"
   EXPECTED_FILES   "ValidCodesOut.bib"
   FILE_REGEX_CHECKS
      "ValidCodesOut.bib" "0–8044–2957–X"
      "ValidCodesOut.bib" "1050–124X"
      "ValidCodesOut.bib" "0-321-14653-0"
      "ValidCodesOut.bib" "0002-9890"
)

# ====== Date unification, numeric months, century leap years and warnings ==
ADD_CLI_TEST(
   NAME   bibtexconv-unify-dates-leap-years-and-warnings
   LABELS bibtexconv
   WRITE_FILES
      "ValidDates.bib" [=[
@Misc{ ValidLeap2000,   author = "A", title = "T", year = "2000", month = "February",  day = "29" }
@Misc{ ValidMonth01,    author = "A", title = "T", year = "2025", month = "1",         day = "31" }
@Misc{ ValidMonth03,    author = "A", title = "T", year = "2025", month = "03",        day = "31" }
@Misc{ ValidMonth04,    author = "A", title = "T", year = "2025", month = "4",         day = "30" }
@Misc{ ValidMonth05,    author = "A", title = "T", year = "2025", month = "05",        day = "31" }
@Misc{ ValidMonth06,    author = "A", title = "T", year = "2025", month = "6",         day = "30" }
@Misc{ ValidMonth07,    author = "A", title = "T", year = "2025", month = "07",        day = "31" }
@Misc{ ValidMonth08,    author = "A", title = "T", year = "2025", month = "8",         day = "31" }
@Misc{ ValidMonth09,    author = "A", title = "T", year = "2025", month = "09",        day = "30" }
@Misc{ ValidMonth10,    author = "A", title = "T", year = "2025", month = "10",        day = "31" }
@Misc{ ValidMonth11,    author = "A", title = "T", year = "2025", month = "11",        day = "30" }
@Misc{ ValidMonth12,    author = "A", title = "T", year = "2025", month = "December",  day = "31" }
]=]
      "InvalidDates.bib" [=[
@Misc{ BadYearLow,   author = "A", title = "T", year = "1699" }
@Misc{ BadYearHigh,  author = "A", title = "T", year = "2099" }
@Misc{ BadNoYear,    author = "A", title = "T", month = "5" }
@Misc{ BadMonthName, author = "A", title = "T", year = "2025", month = "smarch" }
@Misc{ BadNoMonth,   author = "A", title = "T", year = "2025", day = "15" }
@Misc{ BadLeap1900,  author = "A", title = "T", year = "1900", month = "02", day = "29" }
@Misc{ BadLeap2023,  author = "A", title = "T", year = "2023", month = "feb", day = "29" }
@Misc{ BadApr31,     author = "A", title = "T", year = "2025", month = "apr", day = "31" }
@Misc{ BadDayZero,   author = "A", title = "T", year = "2025", month = "may", day = "0" }
]=]
   COMMAND          "$<TARGET_FILE:bibtexconv>" "ValidDates.bib"
                    "--export-to-bibtex=ValidDatesOut.bib" --non-interactive
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "InvalidDates.bib" --non-interactive
   STDERR_NOT_REGEX "WARNING: Entry Valid"
   STDERR_REGEX
      "WARNING: Entry BadYearLow has probably invalid \"year\" section \\(year=1699\\?\\)!"
      "WARNING: Entry BadYearHigh has probably invalid \"year\" section \\(year=2099\\?\\)!"
      "WARNING: Entry BadNoYear has no \"year\" section, but \"month\" or \"day\"!"
      "WARNING: Entry BadMonthName has probably invalid \"month\" section \\(month=smarch\\?\\)!"
      "WARNING: Entry BadNoMonth has no \"month\" section, but \"day\"!"
      "WARNING: Entry BadLeap1900 has invalid \"day\" or \"month\" section \\(year=1900 month=2 day=29\\)!"
      "WARNING: Entry BadLeap2023 has invalid \"day\" or \"month\" section \\(year=2023 month=2 day=29\\)!"
      "WARNING: Entry BadApr31 has invalid \"day\" or \"month\" section \\(year=2025 month=4 day=31\\)!"
      "WARNING: Entry BadDayZero has invalid \"day\" or \"month\" section \\(year=2025 month=5 day=0\\)!"
   EXPECTED_FILES   "ValidDatesOut.bib"
   FILE_REGEX_CHECKS
      "ValidDatesOut.bib" "month = feb"
      "ValidDatesOut.bib" "month = dec"
)

# ====== Pages, numpages and IEEE Xplore / \url{...} unification ============
ADD_CLI_TEST(
   NAME   bibtexconv-unify-pages-numpages-and-urls
   LABELS bibtexconv
   WRITE_FILES
      "ValidPagesUrls.bib" [=[
@Misc{ ValidSinglePage2025,
   author = "Alice",
   title = "Single Page and Wrapped IEEE URL",
   year = "2025",
   pages = "42",
   url = "\url{http://ieeexplore.ieee.org/document/999}"
}
@Misc{ ValidRangePage2025,
   author = "Bob",
   title = "UTF-8 En-Dash Range and Existing isnumber",
   year = "2025",
   pages = "10–20",
   numpages = "11",
   url = "https://ieeexplore.ieee.org/stamp/stamp.jsp?arnumber=1&isnumber=2"
}
]=]
      "InvalidPages.bib" [=[
@Misc{ BadPagesMismatch, author = "A", title = "T", year = "2025", pages = "10-20", numpages = "5" }
@Misc{ BadPagesReversed, author = "A", title = "T", year = "2025", pages = "20--10" }
@Misc{ BadPagesText,     author = "A", title = "T", year = "2025", pages = "TBA" }
@Misc{ BadNumPagesZero,  author = "A", title = "T", year = "2025", numpages = "0" }
@Misc{ BadNumPagesHuge,  author = "A", title = "T", year = "2025", numpages = "1000000" }
]=]
   COMMAND          "$<TARGET_FILE:bibtexconv>" "ValidPagesUrls.bib"
                    "--export-to-bibtex=ValidPagesOut.bib" --non-interactive
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "InvalidPages.bib"
                    "--export-to-bibtex=InvalidPagesOut.bib" --non-interactive
   STDERR_NOT_REGEX "WARNING: Entry Valid"
   STDERR_REGEX
      "WARNING: Entry BadPagesMismatch has inconsistent invalid page numbers and number of pages \\(pages=10--20@SEMICOLON@ numpages=5\\)!"
      "WARNING: Entry BadPagesReversed has possibly invalid page numbers in \"pages\" section \\(pages=20--10\\)!"
      "WARNING: Entry BadPagesText has possibly invalid page numbers in \"pages\" section \\(pages=TBA\\)!"
      "WARNING: Entry BadNumPagesZero has invalid number of pages in \"numpages\" section \\(numpages=0\\)!"
      "WARNING: Entry BadNumPagesHuge has invalid number of pages in \"numpages\" section \\(numpages=1000000\\)!"
   EXPECTED_FILES   "ValidPagesOut.bib" "InvalidPagesOut.bib"
   FILE_REGEX_CHECKS
      "ValidPagesOut.bib"   "pages = \"42\""
      "ValidPagesOut.bib"   "numpages = \"1\""
      "ValidPagesOut.bib"   "pages = \"10--20\""
      "ValidPagesOut.bib"   "numpages = \"11\""
      "ValidPagesOut.bib"   "http://ieeexplore\\.ieee\\.org/document/999\\\\?&isnumber="
      "InvalidPagesOut.bib" "numpages = \"11\""
   FILE_NOT_REGEX_CHECKS
      "ValidPagesOut.bib"   "\\\\url\\{"
      "ValidPagesOut.bib"   "isnumber=2.*isnumber="
)

# ====== IETF XML <seriesInfo>, <format type="TXT"> and <author> variants ===
ADD_CLI_TEST(
   NAME   bibtexconv-ietf-xml-seriesinfo-and-format-types
   LABELS bibtexconv
   WRITE_FILES
      "XmlVariants.bib" [=[
@TechReport{ XmlRfc793,
   author = "{Internet Engineering Task Force} and Postel, Jon",
   title = "Transmission Control Protocol <TCP> & \"Friends\"",
   type = "RFC",
   number = "793",
   institution = "IETF",
   year = "1981",
   month = "09",
   url = "https://www.rfc-editor.org/rfc/rfc793.txt",
   url.mime = "text/plain",
   url.size = "172710"
}
@Misc{ XmlHowPublishedOnly,
   author = "Alice Speaker",
   title = "Standalone Talk",
   howpublished = "Invited Keynote",
   year = "2025",
   url = "https://example.org/slides"
}
@Article{ XmlFullJournal,
   author = "Bob Writer",
   title = "Journal Paper",
   journal = "IEEE Transactions",
   volume = "12",
   number = "4",
   pages = "100--115",
   issn = "2070-1721",
   doi = "10.1000/j-2025",
   year = "2025"
}
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "XmlVariants.bib"
                  "--export-to-separate-xmls=var." --non-interactive
   EXPECTED_FILES
      "var.XmlRfc793.xml"
      "var.XmlHowPublishedOnly.xml"
      "var.XmlFullJournal.xml"
   XMLLINT_FILES
      "var.XmlRfc793.xml"
      "var.XmlHowPublishedOnly.xml"
      "var.XmlFullJournal.xml"
   XPATH_CHECKS
      "var.XmlRfc793.xml"           "//*[local-name()='author' and @initials='' and @surname='Internet Engineering Task Force' and @fullname='Internet Engineering Task Force']"
      "var.XmlRfc793.xml"           "//*[local-name()='author' and @initials='J.' and @surname='Postel']"
      "var.XmlRfc793.xml"           "//*[local-name()='seriesInfo' and @name='RFC' and @value='793']"
      "var.XmlRfc793.xml"           "//*[local-name()='format' and @type='TXT' and @octets='172710']"
      "var.XmlHowPublishedOnly.xml" "//*[local-name()='seriesInfo' and @name='' and @value='Invited Keynote']"
      "var.XmlHowPublishedOnly.xml" "//*[local-name()='format' and @type='']"
      "var.XmlFullJournal.xml"      "//*[local-name()='seriesInfo' and @name='IEEE Transactions' and contains(@value, 'Number 4, Volume 12')]"
)

# ====== Interactive subset exports (-B/-b/-X/-x) and sort tie stability ====
ADD_CLI_TEST(
   NAME   bibtexconv-interactive-subset-exports-and-sort-ties
   LABELS bibtexconv
   WRITE_FILES
      "Subset.bib" [=[
@Misc{ TieFirst,
   author = "Alice",
   title = "First With Volume Two",
   year = "2025",
   month = sep,
   day = "10",
   volume = "2"
}
@Misc{ NoVolDay9,
   author = "Bob",
   title = "Missing Volume Day Nine",
   year = "2025",
   month = sep,
   day = "9"
}
@Misc{ TieSecond,
   author = "Carol",
   title = "Second With Volume Two",
   year = "2025",
   month = sep,
   day = "10",
   volume = "2"
}
@Misc{ UncitedEntry,
   author = "Dave",
   title = "Must Not Be Exported",
   year = "2025"
}
]=]
      "subset1.export" [=[
templatenew
template %{label}\n
cite TieFirst
cite NoVolDay9
cite TieSecond
sort year/descending volume/ascending day/ascending
export
]=]
      "subset2.export" [=[
templatenew
template %{label}\n
cite TieFirst
cite NoVolDay9
cite TieSecond
sort day/ascending volume/descending
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "Subset.bib"
                  -B "CitedOnly.bib" -b "sub-" -x "subxml."
                  -C "Order1.txt" -q
   INPUT_FILE     "subset1.export"
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "Subset.bib"
                  -C "Order2.txt" -q
   INPUT_FILE_2   "subset2.export"
   EXPECTED_FILES
      "CitedOnly.bib"
      "sub-TieFirst.bib"
      "sub-NoVolDay9.bib"
      "sub-TieSecond.bib"
      "subxml.TieFirst.xml"
      "Order1.txt"
      "Order2.txt"
   FORBIDDEN_FILES
      "sub-UncitedEntry.bib"
      "subxml.UncitedEntry.xml"
   XMLLINT_FILES  "subxml.TieFirst.xml"
   FILE_REGEX_CHECKS
      "Order1.txt" "^TieFirst\nTieSecond\nNoVolDay9"
      "Order2.txt" "^NoVolDay9\nTieFirst\nTieSecond"
   FILE_NOT_REGEX_CHECKS
      "CitedOnly.bib" "UncitedEntry"
)

# ====== Output file and download directory I/O failure diagnostics =========
ADD_CLI_TEST(
   NAME   bibtexconv-export-and-download-dir-io-errors
   LABELS bibtexconv
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                   -B "missing_dir/out.bib" --non-interactive
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                   -X "missing_dir/out.xml" --non-interactive
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                   -U -D "missing_parent/Downloads" --non-interactive
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Unable to create BibTeX file missing_dir/out\\.bib!"
      "ERROR: Unable to create XML file missing_dir/out\\.xml!"
      "ERROR: Failed to create download directory:"
)

# ====== Script keyword boundaries, CRLF scripts and >12 monthNames error ===
ADD_CLI_TEST(
   NAME   bibtexconv-script-keyword-boundaries-crlf-and-monthnames-max
   LABELS bibtexconv
   WRITE_FILES
      "crlf.export"     "# Comment with CRLF\r\nciteAll   \t\r\nclear  \r\nutf8Style \t\r\nxmlStyle   \r\ntemplatenew\t \r\ntemplate %{label}\\n\r\ncite SingleRFC5351\r\nexport   \t\r\n"
      "badkw.export"    "citeAllExtra\n"
      "months13.export" "monthNames M1 M2 M3 M4 M5 M6 M7 M8 M9 M10 M11 M12 M13\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                   -q -C "CrlfOut.txt"
   INPUT_FILE      "crlf.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "badkw.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_3    "months13.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Bad command 'citeAllExtra'!"
      "ERROR: There are only 12 month names possible in monthNames!"
   EXPECTED_FILES  "CrlfOut.txt"
   FILE_REGEX_CHECKS
      "CrlfOut.txt" "^SingleRFC5351"
)

# ====== Deprecated template placeholders, fallbacks and subdivisions =======
ADD_CLI_TEST(
   NAME   bibtexconv-template-deprecated-placeholders-and-fallbacks
   LABELS bibtexconv
   WRITE_FILES
      "Fallbacks.bib" [=[
@Book{ SubDay1,
   author = "Jane Doe",
   title = "First on Same Day",
   publisher = "ShortPub",
   howpublished = "Booklet Form",
   year = "2025",
   month = sep,
   day = "10",
   language = "english",
   isbn = "978-3-16-148410-0",
   note = "{ISBN} 978-3-16-148410-0",
   url = "https://example.org/doc.xml",
   url.mime = "application/xml",
   url.size = "2048",
   url.md5 = "0123456789abcdef0123456789abcdef"
}
@Misc{ SubDay2,
   author = "Bob Builder",
   title = "Middle on Same Day",
   year = "2025",
   month = sep,
   day = "10",
   language = "klingon",
   note = "Visible regular note",
   url = "https://example.org/archive.zip",
   url.mime = "application/zip",
   url.size = "1024"
}
@Misc{ SubDay3,
   author = "Carol Last",
   title = "Third on Same Day",
   year = "2025",
   month = sep,
   day = "10",
   url = "https://example.org/readme.txt",
   url.mime = "text/plain",
   url.size = "512"
}
]=]
      "dep.export" [=[
templatenew
template+ %{label}\t%%/%{%}/é—📘
template+ \|[PUB=%$]\|[NOTE=%{note}|NONOTE]
template+ \|[CL=%{content-language}|NOCL]\|[XL=%{xml-language}|NOXL]
template+ \|[T=%{url.type}/DL=%{download-file-name}]
template+ \|[EMPTY:(true%{exec})|WAS_EMPTY]
template+ \|[DEP:%a%{author-give-name}%A][/%{how-published}][/%{url-md5}][/%{url-mime}][/%{url-type}][/%{url-size-kib}]
template+ [%{within-subdivision-month}\|WM][%{within-subdivision-day}\|WD]\n
cite SubDay1
cite SubDay2
cite SubDay3
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "Fallbacks.bib"
                  -q -C "FallbacksOut.txt"
   INPUT_FILE     "dep.export"
   STDERR_REGEX
      "WARNING: author-give-name is deprecated, use author-given-name instead!"
      "WARNING: how-published is deprecated, use howpublished instead!"
      "WARNING: url-md5 is deprecated, use url\\.md5 instead!"
      "WARNING: url-mime is deprecated, use url\\.mime instead!"
      "WARNING: url-type is deprecated, use url\\.type instead!"
      "WARNING: url-size-\\* is deprecated, use url\\.size\\.\\* instead!"
   EXPECTED_FILES "FallbacksOut.txt"
   FILE_REGEX_CHECKS
      "FallbacksOut.txt" "SubDay1\t%/%/é—📘\\|PUB=ShortPub\\|NONOTE\\|CL=english\\|XL=en\\|T=XML/DL=SubDay1\\.xml\\|WAS_EMPTY\\|DEP:Jane/Booklet Form/0123456789abcdef0123456789abcdef/application/xml/XML/2"
      "FallbacksOut.txt" "SubDay2\t%/%/é—📘\\|\\|NOTE=Visible regular note\\|CL=klingon\\|NOXL\\|T=application/zip/DL=SubDay2[.]data\\|WAS_EMPTY\\|DEP:Bob/application/zip/application/zip/1\\|WM\\|WD"
      "FallbacksOut.txt" "SubDay3\t%/%/é—📘\\|\\|NONOTE\\|NOCL\\|NOXL\\|T=TXT/DL=SubDay3\\.txt\\|WAS_EMPTY"
   FILE_NOT_REGEX_CHECKS
      "FallbacksOut.txt" "SubDay1[^\n]*\\|WM"
      "FallbacksOut.txt" "SubDay1[^\n]*\\|WD"
      "FallbacksOut.txt" "SubDay3[^\n]*\\|WM"
      "FallbacksOut.txt" "SubDay3[^\n]*\\|WD"
)

# ====== Template nested/unmatched/unclosed author loop errors ==============
ADD_CLI_TEST(
   NAME   bibtexconv-template-loop-errors
   LABELS bibtexconv
   WRITE_FILES
      "NoAuthor.bib"  "@Misc{ NoAuthor2025, title = \"No Author\", year = \"2025\" }\n"
      "nested.export" "templatenew\ntemplate %a%{author-family-name}%a%A%A\nciteAll\nexport\n"
      "unopen.export" "templatenew\ntemplate %A\nciteAll\nexport\n"
      "noend.export"  "templatenew\ntemplate %a%{author-family-name}\nciteAll\nexport\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE      "nested.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "unopen.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "NoAuthor.bib" -q
   INPUT_FILE_3    "noend.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Unexpected author loop begin %a -> an author loop is still open!"
      "ERROR: Unexpected author loop end %A -> %a author loop begin needed first!"
      "ERROR: Missing %A / %\\{end-author-loop\\} in custom printing template!"
)

# ====== Template unexpected ')', outside-block is? and bad subdivision =====
ADD_CLI_TEST(
   NAME   bibtexconv-template-context-and-subdivision-errors
   LABELS bibtexconv
   WRITE_FILES
      "badparen.export" "templatenew\ntemplate )\nciteAll\nexport\n"
      "outis.export"    "templatenew\ntemplate %{is?2025}\nciteAll\nexport\n"
      "badsub.export"   "templatenew\ntemplate [%{begin-subdivision-week}]\nciteAll\nexport\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE      "badparen.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "outis.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_3    "badsub.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Unexpected '\\)' in custom printing template!"
      "ERROR: Conditional placeholder '%\\{is\\?2025\\}' outside block in custom printing template!"
      "ERROR: Unexpected % placeholder 'begin-subdivision-week' in subdivision part of custom printing template!"
)

# ====== Outside-block %{map:...}, %{exec} and trailing '%' in export =======
ADD_CLI_TEST(
   NAME   bibtexconv-template-outside-block-map-exec-and-trailing-percent
   LABELS bibtexconv
   WRITE_FILES
      "outmap.export"   "templatenew\ntemplate %{map:auth}\nciteAll\nexport\n"
      "outexec.export"  "templatenew\ntemplate %{exec}\nciteAll\nexport\n"
      "trailpct.export" "templatenew\ntemplate %{name}\nciteAll\nexport Trail%\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE      "outmap.export"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_2    "outexec.export"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib" -q
   INPUT_FILE_3    "trailpct.export"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Mapping placeholder '%\\{map:auth\\}' outside block in custom printing template!"
      "ERROR: Placeholder '%\\{exec\\}' outside block in custom printing template!"
      "ERROR: Bad naming template \"Trail%\"!"
)

# ====== URL check HTTP 404, UPDATED diagnostics, C->TXT and -D backfill ====
ADD_CLI_TEST(
   NAME      bibtexconv-check-urls-http-404-updates-and-backfill
   LABELS    bibtexconv
   MAKE_DIRS "empty_srv" "Downloads"
   WRITE_FILES
      "payloads/c-rfc.txt" [=[
#include <stdio.h>
int main(void)
{
   return 0@SEMICOLON@
}
]=]
      "payloads/backfill.pdf" "%PDF-1.4\n%Backfill PDF payload\n%%EOF\n"
      "UrlCheckCases.bib" [=[
% Top-level comment skipped by checkAllURLs

@Online{ UpdatedEntry2025,
   author = "Alice",
   title = "Changed MIME Size and MD5 plus C Source Normalization",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/c-rfc.txt",
   url.mime = "application/xml",
   url.size = "99999",
   url.md5 = "00000000000000000000000000000000"
}
@Online{ StickyIgnoreMD5,
   author = "Bob",
   title = "Preserves Ignore MD5 Without -w",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/backfill.pdf",
   url.mime = "application/pdf",
   url.size = "36",
   url.md5 = "ignore"
}
@Online{ BackfillMissingDownload,
   author = "Carol",
   title = "Metadata Present But File Missing From Downloads",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/backfill.pdf",
   url.mime = "application/pdf",
   url.size = "36",
   url.checked = "2025-01-01 00:00:00 UTC"
}
]=]
      "interactive-check.export" "citeAll\nexport\n"
   COMMAND       "${PYTHON3}" "${CMAKE_CURRENT_SOURCE_DIR}/with-http-server.py"
                 "empty_srv"
                 "${TESTDATA_DIR}/LocalURLReferences.bib.in"
                 "LocalURL404.bib"
                 --
                 "$<TARGET_FILE:bibtexconv>" "LocalURL404.bib"
                 --check-urls --non-interactive
   EXPECTED_EXIT NONZERO
   COMMAND_2     "$<TARGET_FILE:bibtexconv>" "UrlCheckCases.bib"
                 -U -u -D "Downloads"
                 -B "UrlCases1.bib" -C "InteractiveCheck.txt" -q
   INPUT_FILE_2  "interactive-check.export"
   COMMAND_3     "$<TARGET_FILE:bibtexconv>" "UrlCases1.bib"
                 -U -u -D "Downloads"
                 -B "UrlCases2.bib" --non-interactive
   STDERR_REGEX
      "FAILED http://127\\.0\\.0\\.1:[^\n]*/sample-paper\\.pdf - HTTP returns code 404!"
      "UPDATED file://[^\n]*/payloads/c-rfc\\.txt: old mime type has been application/xml, new type mime is text/plain"
      "UPDATED file://[^\n]*/payloads/c-rfc\\.txt: old size has been 99999, new size is "
      "UPDATED file://[^\n]*/payloads/c-rfc\\.txt: old MD5 has been 00000000000000000000000000000000, new MD5 is "
      "Skipping URL of BackfillMissingDownload \\(already available as Downloads/BackfillMissingDownload\\.pdf\\)\\."
   EXPECTED_FILES
      "UrlCases1.bib"
      "UrlCases2.bib"
      "Downloads/UpdatedEntry2025.txt"
      "Downloads/BackfillMissingDownload.pdf"
   COMPARE_BIB_FILES "UrlCases1.bib" "UrlCases2.bib"
   FILE_REGEX_CHECKS
      "UrlCases1.bib" "url\\.mime = \"text/plain\""
      "UrlCases1.bib" "url\\.md5 = \"ignore\""
)

# ====== Full LaTeX accent, caron, macron, cedilla and ligature table =======
ADD_CLI_TEST(
   NAME   bibtexconv-latex-accents-ligatures-and-symbol-table
   LABELS bibtexconv
   WRITE_FILES
      "Accents.bib" [=[
@Misc{ Accents1,
   author = "Alice",
   title = "{\"a}{\"o}{\"u}{\"A}{\"O}{\"U} {\'a}{\'A}{\'e}{\'E}{\'i}{\'\i}{\'I}{\"i}{\"\i}{\"I}{\'o}{\'O}{\'u}{\'U}{\'y}{\'Y}{\"y}{\"Y}",
   note = "{\`a}{\`A}{\`e}{\`E}{\`i}{\`\i}{\`I}{\`o}{\`O}{\`u}{\`U} {^e}{\^e}{^E}{\^E}{^u}{\^u}{^U}{\^U}{^i}{\^i}{\^\i}{^I}{\^I}{^o}{\^o}{^O}{\^O}{^a}{\^a}{^A}{\^A}",
   year = "2025"
}
@Misc{ Accents2,
   author = "Bob",
   title = "{~a}{\~a}{~A}{\~A}{~n}{\~n}{~N}{\~N}{~o}{\~o}{~O}{\~O}~end",
   note = "\c{s}\c{S} \={u}\={U} \c{c}\c{C}\C{C} {\'c}{\'C} \v{c}\v{C}\v{e}\v{E}\v{r}\v{R}\v{s}\v{S}\v{z}\v{Z} {\ae}{\AE}{\o}{\O}\r{a}{\aa}\r{A}{\AA}{\ss}\ss{}",
   year = "2025"
}
]=]
      "accents-utf8.export" [=[
utf8Style
nbsp [NB]
templatenew
template %{label}: %{title} / %{note}\n
cite Accents1
cite Accents2
export
]=]
      "accents-xml.export" [=[
xmlStyle
echo <?xml version="1.0" encoding="UTF-8"?>\n<accents>\n
templatenew
template <item id="%{label}"><t>%{title}</t><n>%{note}</n></item>\n
cite Accents1
cite Accents2
export
echo </accents>\n
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "Accents.bib"
                  -q -C "AccentsUTF8.txt"
   INPUT_FILE     "accents-utf8.export"
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "Accents.bib"
                  -q -C "AccentsXML.xml"
   INPUT_FILE_2   "accents-xml.export"
   EXPECTED_FILES "AccentsUTF8.txt" "AccentsXML.xml"
   XMLLINT_FILES  "AccentsXML.xml"
   FILE_REGEX_CHECKS
      "AccentsUTF8.txt" "Accents1: äöüÄÖÜ áÁéÉííÍïïÏóÓúÚýÝÿŸ / àÀèÈììÌòÒùÙ êêÊÊûûÛÛîîîÎÎôôÔÔââÂÂ"
      "AccentsUTF8.txt" "Accents2: ããÃÃññÑÑõõÕÕ\\[NB\\]end / şŞ ūŪ çÇÇ ćĆ čČěĚřŘšŠžŽ æÆøØååÅÅßß"
      "AccentsXML.xml"  "<t>ããÃÃññÑÑõõÕÕ end</t><n>şŞ ūŪ çÇÇ ćĆ čČěĚřŘšŠžŽ æÆøØååÅÅßß</n>"
)

# ====== XML language table, processBackslash and extractToken escapes ======
ADD_CLI_TEST(
   NAME   bibtexconv-xml-languages-and-backslash-escapes
   LABELS bibtexconv
   WRITE_FILES
      "Languages.bib" [=[
@Misc{ L01, author = "A", title = "T", year = "2025", language = "german" }
@Misc{ L02, author = "A", title = "T", year = "2025", language = "austrian" }
@Misc{ L03, author = "A", title = "T", year = "2025", language = "NAUSTRIAN" }
@Misc{ L04, author = "A", title = "T", year = "2025", language = "USenglish" }
@Misc{ L05, author = "A", title = "T", year = "2025", language = "american" }
@Misc{ L06, author = "A", title = "T", year = "2025", language = "UKenglish" }
@Misc{ L07, author = "A", title = "T", year = "2025", language = "british" }
@Misc{ L08, author = "A", title = "T", year = "2025", language = "canadian" }
@Misc{ L09, author = "A", title = "T", year = "2025", language = "australian" }
@Misc{ L10, author = "A", title = "T", year = "2025", language = "newzealand" }
@Misc{ L11, author = "A", title = "T", year = "2025", language = "nynorsk" }
@Misc{ L12, author = "A", title = "T", year = "2025", language = "french" }
@Misc{ L13, author = "A", title = "T", year = "2025", language = "francais" }
@Misc{ L14, author = "A", title = "T", year = "2025", language = "italian" }
@Misc{ L15, author = "A", title = "T", year = "2025", language = "spanish" }
@Misc{ L16, author = "A", title = "T", year = "2025", language = "portuguese" }
@Misc{ L17, author = "A", title = "T", year = "2025", language = "swedish" }
@Misc{ L18, author = "A", title = "T", year = "2025", language = "danish" }
@Misc{ L19, author = "A", title = "T", year = "2025", language = "dutch" }
@Misc{ L20, author = "A", title = "T", year = "2025", language = "latin" }
@Misc{ L21, author = "A", title = "T", year = "2025", language = "chinese" }
@Misc{ L22, author = "A", title = "T", year = "2025", language = "japanese" }
@Misc{ L23, author = "A", title = "T", year = "2025", language = "arabic" }
@Misc{ L24, author = "A", title = "T", year = "2025", language = "farsi" }
@Misc{ L25, author = "A", title = "T", year = "2025", language = "korean" }
@Misc{ L26, author = "A", title = "T", year = "2025", language = "russian" }
@Misc{ L27, author = "A", title = "T", year = "2025", language = "GREEK" }
]=]
      "lang.export" [=[
echo ESC:\ \'\x42\x4Z\x4\q\n
templatenew
template %{label}=%{xml-language}[/%{anchor}][/%{custom-1}][/%{custom-2}]\n
citeAll
clear
cite L01 My\ Anchor "Quoted \"Val\"" # inline comment ignored by extractToken
cite L02 "Unclosed Quoted Anchor
export
templatenew
template %{xml-language},
clear
citeAll
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "Languages.bib"
                  -q -C "LanguagesOut.txt"
   INPUT_FILE     "lang.export"
   EXPECTED_FILES "LanguagesOut.txt"
   FILE_REGEX_CHECKS
      "LanguagesOut.txt" "^ESC: 'B\\\\x4Z\\\\x4\\\\q"
      "LanguagesOut.txt" "L01=de/My Anchor/Quoted \"Val\"\n"
      "LanguagesOut.txt" "L02=de-AT/Unclosed Quoted Anchor\n"
      "LanguagesOut.txt" "de,de-AT,de-AT,en-US,en-US,en-GB,en-GB,en-CA,en-AU,en-NZ,nn-NO,fr,fr,it,es,pt,sv,da,nl,la,zh-CN,ja-JP,arb,fas,ko,ru,el,"
   FILE_NOT_REGEX_CHECKS
      "LanguagesOut.txt" "inline comment"
)

# ====== URI tilde preservation and out-of-loop / zero-value guards =========
ADD_CLI_TEST(
   NAME   bibtexconv-uri-tilde-preservation-and-template-guards
   LABELS bibtexconv
   WRITE_FILES
      "UriAndGuards.bib" [=[
@Software{ UriEntry2025,
   author = "Thomas Dreibholz",
   title = "Title~With~Tilde",
   year = "2025",
   month = "invalidmonth",
   url = "https://www.nntb.no/~dreibh/bibtexconv/",
   doi = "10.1000/~dreibh",
   urn = "urn:example:~dreibh",
   file = "https://example.org/~dreibh/file.pdf",
   repository = "https://git.example.org/~dreibh/repo.git",
   url.size = "0"
}
]=]
      "uri.export" [=[
nbsp \x26nbsp@SEMICOLON@
linebreak <BR>
templatenew
template+ T=%{title}\|U=%{url}\|D=%{doi}\|N=%{urn}\|F=%{file}\|R=%{repository}
template+ \|OUT=[%{author-family-name}|NOFAM]/[%{author-given-name}|NOGIV]/[%{author-initials}|NOINI]
template+ /[%{is-first-author?}Y|N][%{is-not-first-author?}Y|N][%{is-last-author?}Y|N][%{is-not-last-author?}Y|N]
template+ \|SZ=[%{url.size.b}|ZEROSZ]\|MN=[%{month-name}|BADMON]/%{month-number}\n
cite UriEntry2025
export
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "UriAndGuards.bib"
                  -q -C "UriOut.txt"
   INPUT_FILE     "uri.export"
   STDERR_REGEX   "WARNING: Entry UriEntry2025 has probably invalid \"month\" section"
   EXPECTED_FILES "UriOut.txt"
   FILE_REGEX_CHECKS
      "UriOut.txt" "T=Title@NBSP@With@NBSP@Tilde"
      "UriOut.txt" "U=https://www\\.nntb\\.no/~dreibh/bibtexconv/"
      "UriOut.txt" "D=10\\.1000/~dreibh\\|N=urn:example:~dreibh\\|F=https://example\\.org/~dreibh/file\\.pdf\\|R=https://git\\.example\\.org/~dreibh/repo\\.git"
      "UriOut.txt" "OUT=NOFAM/NOGIV/NOINI/NNNN\\|SZ=ZEROSZ\\|MN=BADMON/0"
)

# ====== Series/abstract braces, '--' dash file, >8 sort keys and -b/-x err =
ADD_CLI_TEST(
   NAME   bibtexconv-series-abstract-braces-and-separate-io-errors
   LABELS bibtexconv
   WRITE_FILES
      "-DashInput.bib" [=[
@InCollection{ BraceTest2025,
   author = "Alice",
   title = "{Alpha} and {Beta}",
   booktitle = "Collection Book",
   series = "Lecture Notes Series",
   abstract = "Detailed abstract with {Braces}.",
   publisher = "Test Press",
   year = "2025",
   month = sep,
   day = "10",
   volume = "1",
   number = "2",
   chapter = "3",
   pages = "1--5",
   edition = "2nd",
   note = "Extra"
}
]=]
      "sort9.export" [=[
templatenew
template %{label}\n
citeAll
sort year/A month/A day/A volume/A number/A chapter/A pages/A edition/A note/A
export
]=]
   COMMAND           "$<TARGET_FILE:bibtexconv>" --non-interactive
                     "--export-to-bibtex=DashPass1.bib" -- "-DashInput.bib"
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "DashPass1.bib"
                     -C "Sort9Out.txt" -b "missing_dir/sub-" -q
   INPUT_FILE_2      "sort9.export"
   EXPECTED_EXIT_2   NONZERO
   COMMAND_3         "$<TARGET_FILE:bibtexconv>" "DashPass1.bib"
                     -x "missing_dir/sub." --non-interactive
   EXPECTED_EXIT_3   NONZERO
   STDERR_REGEX
      "ERROR: Unable to create BibTeX file missing_dir/sub-BraceTest2025\\.bib!"
      "ERROR: Unable to create XML file missing_dir/sub\\.BraceTest2025\\.xml!"
   EXPECTED_FILES    "DashPass1.bib" "Sort9Out.txt"
   FILE_REGEX_CHECKS
      "DashPass1.bib" "title = \"\\{\\{Alpha\\} and \\{Beta\\}\\}\""
      "DashPass1.bib" "series = \"\\{Lecture Notes Series\\}\""
      "DashPass1.bib" "abstract = \"\\{Detailed abstract with \\{Braces\\}\\.\\}\""
      "Sort9Out.txt"  "^BraceTest2025"
)

# ====== URL check mkdir + single-quote shellQuote and same-size MD5 -w =====
ADD_CLI_TEST(
   NAME   bibtexconv-check-urls-mkdir-shellquote-and-xml-md5-ignore
   LABELS bibtexconv
   WRITE_FILES
      "payloads/quoted.pdf"    "%PDF-1.4\n%Single-quote dir test\n%%EOF\n"
      "payloads/samesize.html" "<!DOCTYPE html>\n<html><body>BBBB</body></html>\n"
      "payloads/samesize.xml"  "<?xml version=\"1.0\"?><root>BBBBBBBB</root>\n"
      "QuoteAndMd5.bib" [=[
@Online{ QuoteDirTest2025,
   author = "Alice",
   title = "Download Directory With Quote and Space",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/quoted.pdf"
}
@Online{ SameSizeHtml2025,
   author = "Bob",
   title = "Same Size Changed MD5 HTML",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/samesize.html",
   url.mime = "text/html",
   url.size = "47",
   url.md5 = "00000000000000000000000000000000"
}
@Online{ SameSizeXml2025,
   author = "Carol",
   title = "Same Size Changed MD5 XML",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/samesize.xml",
   url.mime = "application/xml",
   url.size = "43",
   url.md5 = "11111111111111111111111111111111"
}
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "QuoteAndMd5.bib"
                  -U -w -D "Auto'Dir Space"
                  -B "QuoteAndMd5Out.bib" --non-interactive
   STDERR_REGEX
      "\\[MD5 change for HTML/XML document -> setting url\\.md5=\"ignore\"\\]"
   STDERR_NOT_REGEX
      "Size change for HTML/XML document"
   EXPECTED_FILES
      "QuoteAndMd5Out.bib"
      "Auto'Dir Space/QuoteDirTest2025.pdf"
   FILE_REGEX_CHECKS
      "QuoteAndMd5Out.bib" "url\\.md5 = \"ignore\""
)

# ====== Braced strings, CRLF in strings and multi-file error cleanup =======
ADD_CLI_TEST(
   NAME   bibtexconv-lexer-braced-strings-crlf-and-parse-cleanup
   LABELS bibtexconv
   WRITE_FILES
      "BracedAndCrlf.bib" "@Book{ BracedEntry2025,\r\n   AUTHOR = {Alice Smith and {Beta Corp}},\r\n   TITLE = {Braced {Inner {Deep}}\r\nSecondLine and Escaped \\{braces\\} and \\\\},\r\n   PUBLISHER = {Braced Press},\r\n   YEAR = {2025},\r\n   zfield = {Zeta},\r\n   afield = {Alpha}\r\n}\r\n@Article{ CrlfQuoted2025,\r\n   author = \"Bob Jones\",\r\n   title = \"QuotedLine1\r\nQuotedLine2\",\r\n   journal = \"CRLF Journal\",\r\n   year = \"2025\",\r\n   note = \"Note with } unbalanced brace\"\r\n}\r\n"
      "AtBrace.bib" "@{ NoType\n"
   COMMAND           "$<TARGET_FILE:bibtexconv>" "BracedAndCrlf.bib"
                     "--export-to-bibtex=BracedPass1.bib" --non-interactive
   COMMAND_2         "$<TARGET_FILE:bibtexconv>" "BracedPass1.bib"
                     "--export-to-bibtex=BracedPass2.bib" --non-interactive
   COMMAND_3         "$<TARGET_FILE:bibtexconv>" "BracedAndCrlf.bib" "AtBrace.bib" --non-interactive
   EXPECTED_EXIT_3   NONZERO
   STDERR_REGEX      "ERROR in line 1:"
   EXPECTED_FILES    "BracedPass1.bib" "BracedPass2.bib"
   COMPARE_BIB_FILES "BracedPass1.bib" "BracedPass2.bib"
   FILE_REGEX_CHECKS
      "BracedPass1.bib" [=[SecondLine and Escaped \\{braces\\} and \\\\}"]=]
      "BracedPass1.bib" "afield = \"Alpha\",\n\tzfield = \"Zeta\""
      "BracedPass1.bib" "QuotedLine1\nQuotedLine2"
      "BracedPass1.bib" "note = \"Note with } unbalanced brace\""
)

# ====== Multi-file missing 2nd input and whitespace-only input errors ======
ADD_CLI_TEST(
   NAME   bibtexconv-multifile-missing-second-and-whitespace-only-errors
   LABELS bibtexconv
   WRITE_FILES
      "WhitespaceOnly.bib" "   \n\t  \r\n"
   COMMAND         "$<TARGET_FILE:bibtexconv>" "${TESTDATA_DIR}/SingleEntry.bib"
                   "nonexistent-second.bib" -n
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "WhitespaceOnly.bib" -n
   EXPECTED_EXIT_2 NONZERO
   STDERR_REGEX
      "ERROR: Unable to open BibTeX input file nonexistent-second\\.bib!"
      "ERROR in line 3:"
)

# ====== Mapping escapes/quotes/short rows and CLI note/colon edge cases ====
ADD_CLI_TEST(
   NAME   bibtexconv-mappings-quotes-escapes-short-rows-and-colon-errors
   LABELS bibtexconv
   WRITE_FILES
      "special.map" "KeyCol\tValCol\r\nShortRowOnlyOneCol\r\n\"DupKey\"\t\"OldVal\"\r\n\"DupKey\"\t\"NewVal\"\r\n\\ LeadingSpace\tLeadingVal\r\nmid\"quoted space\"key\tMidQuoteVal\r\n"
      "MapCases.bib" [=[
@Misc{ OnlyIsbnNote2025,
   note = "ISBN 0-00-000000-0 only field"
}
@Book{ BothIsbnAndIssn2025,
   author = "Alice",
   title = "Book With Both ISBN and ISSN",
   publisher = "Test Press",
   year = "2025",
   url = "https://example.org/book.pdf",
   isbn = "978-3-16-148410-0",
   issn = "2070-1721",
   note = "ISSN 0000-0000 unbraced stale note"
}
]=]
      "map-special.export" [=[
templatenew
template [DupKey%{map:m}]/[\\ LeadingSpace%{map:m}]/[mid"quoted space"key%{map:m}]\n
cite OnlyIsbnNote2025
export
]=]
   COMMAND         "$<TARGET_FILE:bibtexconv>" "MapCases.bib"
                   -m "m:special.map:KeyCol:ValCol"
                   -s _ -l / -q
                   --add-url-command
                   --skip-notes-with-isbn-and-issn
                   -B "SkippedNotes.bib"
                   -C "MapSpecialOut.txt"
   INPUT_FILE      "map-special.export"
   COMMAND_2       "$<TARGET_FILE:bibtexconv>" "MapCases.bib"
                   -n --add-notes-with-isbn-and-issn
                   -B "AddedBoth.bib"
   COMMAND_3       "$<TARGET_FILE:bibtexconv>" "MapCases.bib"
                   -m "a:b:c" -n
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX    "ERROR: Bad mapping specification a:b:c!"
   EXPECTED_FILES  "SkippedNotes.bib" "AddedBoth.bib" "MapSpecialOut.txt"
   FILE_REGEX_CHECKS
      "MapSpecialOut.txt" "^NewVal/LeadingVal/MidQuoteVal"
      "SkippedNotes.bib"  "@Misc\\{ OnlyIsbnNote2025,\n\n\\}"
      "AddedBoth.bib"     "note = \"\\{ISBN\\} 978-3-16-148410-0\""
   FILE_NOT_REGEX_CHECKS
      "SkippedNotes.bib"  "stale note"
      "AddedBoth.bib"     "note = \"\\{ISSN\\}"
      "MapSpecialOut.txt" "OldVal"
)

# ====== Comment subdivision lookahead and XML target attribute escaping ====
ADD_CLI_TEST(
   NAME   bibtexconv-comments-subdivisions-and-xml-target-escaping
   LABELS bibtexconv
   WRITE_FILES
      "SubComments.bib" [=[
% Leading comment before SubC1
@Misc{ SubC1, author = "Alice", title = "First",  year = "2025" }
% Middle comment 1
% Middle comment 2
@Misc{ SubC2, author = "Bob",   title = "Second", year = "2025" }
% Middle comment 3
@Misc{ SubC3, author = "Carol", title = "Third",  year = "2025" }
% Trailing comment 1
% Trailing comment 2
]=]
      "sub-comments.export" [=[
templatenew
template [%{begin-subdivision-year}B:]%{label}[%{within-subdivision-year}:W][%{end-subdivision-year}:E]\n
citeAll
export
]=]
      "XmlCommentTarget.bib" [=[
% Leading XML comment
@Misc{ TargetEscapeEntry,
   author = "Alice",
   title = "Undated Entry With Special Target Characters",
   url = "https://example.org/~user/a--b?x=1&y=2&t=<tag>&q=\"quot\"&s='apos'",
   url.mime = "invalidmime"
}
% Trailing XML comment
]=]
   COMMAND        "$<TARGET_FILE:bibtexconv>" "SubComments.bib"
                  -q -C "SubCommentsOut.txt"
   INPUT_FILE     "sub-comments.export"
   COMMAND_2      "$<TARGET_FILE:bibtexconv>" "XmlCommentTarget.bib"
                  -n -X "SingleCommentTarget.xml"
   EXPECTED_FILES "SubCommentsOut.txt" "SingleCommentTarget.xml"
   XMLLINT_FILES  "SingleCommentTarget.xml"
   XPATH_CHECKS
      "SingleCommentTarget.xml" "//*[local-name()='reference' and @anchor='TargetEscapeEntry' and contains(@target, '~user/a--b') and contains(@target, '<tag>')]"
      "SingleCommentTarget.xml" "//*[local-name()='format' and @type='']"
   XPATH_NOT_CHECKS
      "SingleCommentTarget.xml" "//*[local-name()='date']"
   FILE_REGEX_CHECKS
      "SubCommentsOut.txt"      "^B:SubC1\nSubC2:W\nSubC3:E"
      "SingleCommentTarget.xml" "<!-- 1 -->"
      "SingleCommentTarget.xml" "<!-- 2 -->"
)

# ====== pdfinfo extraction, empty --store-downloads= and rename() failure ==
ADD_CLI_TEST(
   NAME      bibtexconv-url-pdfinfo-empty-download-dir-and-rename-error
   LABELS    bibtexconv
   MAKE_DIRS "bin" "payloads" "Downloads"
   WRITE_FILES
      "bin/pdfinfo" [=[#!/bin/sh
if grep DOC1_MARKER "$1" >/dev/null 2>&1
then
   printf "Pages:          18\nPage size:      595 x 842 pts (A4)\nKeywords:       SCTP, RSerPool\n"
else
   printf "Pages:          0\nPage size:         \nKeywords:       IgnoredKeywords\n"
fi
]=]
      "run_with_pdfinfo.py" [=[
import os
import subprocess
import sys

os.chmod("bin/pdfinfo", 0o755)
env = dict(os.environ)
env["PATH"] = os.path.abspath("bin") + os.pathsep + env.get("PATH", "")
sys.exit(subprocess.call(sys.argv[1:], env=env))
]=]
      "payloads/doc1.pdf" "%PDF-1.4\n%DOC1_MARKER\n%%EOF\n"
      "payloads/doc2.pdf" "%PDF-1.4\n%DOC2_MARKER\n%%EOF\n"
      "PdfMeta.bib" [=[
@Article{ PdfExtract2025,
   author = "Alice",
   title = "Extract PDF Metadata",
   journal = "Journal",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/doc1.pdf"
}
@Article{ PdfExistingKw2025,
   author = "Bob",
   title = "Keep Keywords and Clear Empty Page Size",
   journal = "Journal",
   year = "2025",
   keywords = "MyOwnKeywords",
   url.pagesize = "OldPageSize",
   url = "file://@WORK_DIR_URL@/payloads/doc2.pdf"
}
]=]
      "FailRename.bib" [=[
@Online{ MissingSubdir/FailRename2025,
   author = "Carol",
   title = "Slash In Key Causes Rename Error",
   year = "2025",
   url = "file://@WORK_DIR_URL@/payloads/doc1.pdf"
}
]=]
   COMMAND          "${PYTHON3}" "run_with_pdfinfo.py"
                    "$<TARGET_FILE:bibtexconv>" "PdfMeta.bib"
                    -U "--store-downloads=" -B "PdfMetaOut.bib" -n
   COMMAND_2        "$<TARGET_FILE:bibtexconv>" "PdfMetaOut.bib"
                    -U "--store-downloads=" -q -n
   COMMAND_3        "${PYTHON3}" "run_with_pdfinfo.py"
                    "$<TARGET_FILE:bibtexconv>" "FailRename.bib"
                    -U -D "Downloads" -n
   EXPECTED_EXIT_3  NONZERO
   STDERR_REGEX     "FAILED to store download file Downloads/MissingSubdir/FailRename2025\\.pdf:"
   STDERR_NOT_REGEX "Skipping URL of PdfExtract2025"
   EXPECTED_FILES
      "PdfMetaOut.bib"
      "PdfExtract2025.pdf"
      "PdfExistingKw2025.pdf"
   FILE_REGEX_CHECKS
      "PdfMetaOut.bib" "numpages = \"18\""
      "PdfMetaOut.bib" "url\\.pagesize = \"595 x 842 pts \\(A4\\)\""
      "PdfMetaOut.bib" "url\\.keywords = \"SCTP, RSerPool\""
      "PdfMetaOut.bib" "keywords = \"MyOwnKeywords\""
   FILE_NOT_REGEX_CHECKS
      "PdfMetaOut.bib" "IgnoredKeywords"
      "PdfMetaOut.bib" "OldPageSize"
)

# ====== HTTP 302 redirect and IEEExplore dynamic <frame src> extraction ====
ADD_CLI_TEST(
   NAME      bibtexconv-url-http-redirect-and-ieeexplore-dynamic-frame
   LABELS    bibtexconv
   MAKE_DIRS "Downloads"
   WRITE_FILES
      "with_redirect_and_ieee_proxy.py" [=[
import http.server
import os
import socketserver
import subprocess
import sys
import threading


class LocalThreadingHTTPServer(http.server.ThreadingHTTPServer):
    def server_bind(self):
        socketserver.TCPServer.server_bind(self)
        host, port = self.server_address[:2]
        self.server_name = host
        self.server_port = port


class Handler(http.server.BaseHTTPRequestHandler):
    def log_message(self, fmt, *args):
        pass

    def do_GET(self):
        port = self.server.server_address[1]
        if self.path == "/redirect-start":
            self.send_response(302)
            self.send_header("Location", f"http://127.0.0.1:{port}/redirect-target.txt")
            self.send_header("Content-Length", "0")
            self.end_headers()
        elif self.path == "/redirect-target.txt":
            body = b"Redirected plain text payload\n"
            self.send_response(200)
            self.send_header("Content-Type", "text/plain")
            self.send_header("Content-Length", str(len(body)))
            self.end_headers()
            self.wfile.write(body)
        elif self.path.startswith("http://ieeexplore.ieee.org/"):
            html = (
                "<html><frameset>"
                f'<frame src="http://127.0.0.1:{port}/framed-paper.pdf">'
                "</frameset></html>\n"
            ).encode("utf-8")
            self.send_response(200)
            self.send_header("Content-Type", "text/html")
            self.send_header("Content-Length", str(len(html)))
            self.end_headers()
            self.wfile.write(html)
        elif self.path == "/framed-paper.pdf":
            pdf = b"%PDF-1.4\n%IEEE framed PDF payload\n%%EOF\n"
            self.send_response(200)
            self.send_header("Content-Type", "application/pdf")
            self.send_header("Content-Length", str(len(pdf)))
            self.end_headers()
            self.wfile.write(pdf)
        else:
            self.send_response(404)
            self.send_header("Content-Length", "0")
            self.end_headers()


server = LocalThreadingHTTPServer(("127.0.0.1", 0), Handler)
port = server.server_address[1]
thread = threading.Thread(target=server.serve_forever, daemon=True)
thread.start()

bib = (
    "@Online{ RedirectEntry2025,\n"
    '   author = "Alice",\n'
    '   title = "HTTP 302 Redirect Test",\n'
    '   year = "2025",\n'
    f'   url = "http://127.0.0.1:{port}/redirect-start"\n'
    "}\n"
    "@Online{ IeeeFrameEntry2025,\n"
    '   author = "Bob",\n'
    '   title = "IEEExplore Dynamic Frame Test",\n'
    '   year = "2025",\n'
    '   url = "http://ieeexplore.ieee.org/stamp/stamp.jsp?tp=&arnumber=12345&isnumber=67890"\n'
    "}\n"
)
with open("RedirectAndIEEE.bib", "w", encoding="utf-8") as fh:
    fh.write(bib)

env = dict(os.environ)
env["http_proxy"] = f"http://127.0.0.1:{port}"
env.pop("HTTP_PROXY", None)
env.pop("all_proxy", None)
env.pop("ALL_PROXY", None)
env["NO_PROXY"] = "127.0.0.1,localhost"
env["no_proxy"] = "127.0.0.1,localhost"

rc = subprocess.call(sys.argv[1:], env=env)
server.shutdown()
sys.exit(rc)
]=]
   COMMAND        "${PYTHON3}" "with_redirect_and_ieee_proxy.py"
                  "$<TARGET_FILE:bibtexconv>" "RedirectAndIEEE.bib"
                  -U -D "Downloads" -B "RedirectAndIEEEOut.bib" -n
   STDERR_REGEX   "\\[IEEExplore->http://127\\.0\\.0\\.1:[0-9]+/framed-paper\\.pdf\\]"
   EXPECTED_FILES
      "RedirectAndIEEEOut.bib"
      "Downloads/RedirectEntry2025.txt"
      "Downloads/IeeeFrameEntry2025.pdf"
   FILE_REGEX_CHECKS
      "RedirectAndIEEEOut.bib" "url\\.mime = \"text/plain\""
      "RedirectAndIEEEOut.bib" "url\\.mime = \"application/pdf\""
)

# ====== UTF-8 bounds in ISBN/ISSN, page limits, URL spaces and loop skip ===
ADD_CLI_TEST(
   NAME   bibtexconv-unify-utf8-bounds-page-limits-and-loop-escape-skip
   LABELS bibtexconv
   WRITE_FILES
      "write_bad_utf8.py" [=[
with open("BadUtf8.bib", "wb") as fh:
    fh.write(
        b'@Misc{ BadIsbnUtf8, author = "A", title = "T", year = "2025", isbn = "0-8044-\xff-2957-X" }\n'
        b'@Misc{ BadIssnUtf8, author = "B", title = "T", year = "2025", issn = "2070-\xc3" }\n'
    )
]=]
      "BoundsValid.bib" [=[
@Book{ Utf8IsbnIssn2025,
   author = "Alice",
   title = "2-Byte and 4-Byte UTF-8 Separators",
   publisher = "Press",
   year = "2025",
   pages = "42--42",
   isbn = "0·8044📘2957-X",
   issn = "2070·1721",
   url = "https://example.org/file with\ spaces.pdf"
}
@Misc{ MaxValidNumPages2025,
   title = "Authorless Max Valid NumPages",
   year = "2025",
   numpages = "999998"
}
]=]
      "BoundsInvalid.bib" [=[
@Misc{ Feb29NoYear,      author = "A", title = "T", month = "feb", day = "29" }
@Misc{ BadZeroStartPage, author = "A", title = "T", year = "2025", pages = "0--10" }
@Misc{ BadNumPagesMax,   author = "A", title = "T", year = "2025", numpages = "999999" }
]=]
      "loop-skip.export" [=[
templatenew
template %{label}:[%a\%A/%{author-family-name}%A|NO_AUTHOR]\n
citeAll
export
]=]
   COMMAND      "${PYTHON3}" "write_bad_utf8.py"
   COMMAND_2    "$<TARGET_FILE:bibtexconv>" "BoundsValid.bib"
                -B "BoundsValidOut.bib" -C "LoopSkipOut.txt" -q
   INPUT_FILE_2 "loop-skip.export"
   COMMAND_3    "$<TARGET_FILE:bibtexconv>" "BadUtf8.bib" "BoundsInvalid.bib" -n
   STDERR_NOT_REGEX
      "WARNING: Entry Utf8IsbnIssn2025"
      "WARNING: Entry Feb29NoYear has invalid"
      "WARNING: Entry MaxValidNumPages2025 has invalid"
   STDERR_REGEX
      "WARNING: Entry BadIsbnUtf8 has invalid characters in \"isbn\" section"
      "WARNING: Entry BadIssnUtf8 has invalid characters in \"issn\" section"
      "WARNING: Entry Feb29NoYear has no \"year\" section, but \"month\" or \"day\"!"
      "WARNING: Entry BadZeroStartPage has possibly invalid page numbers in \"pages\" section \\(pages=0--10\\)!"
      "WARNING: Entry BadNumPagesMax has invalid number of pages in \"numpages\" section \\(numpages=999999\\)!"
   EXPECTED_FILES "BoundsValidOut.bib" "LoopSkipOut.txt"
   FILE_REGEX_CHECKS
      "BoundsValidOut.bib" "pages = \"42\""
      "BoundsValidOut.bib" "numpages = \"1\""
      "BoundsValidOut.bib" "numpages = \"999998\""
      "BoundsValidOut.bib" "https://example\\.org/file\\\\%20with\\\\%20spaces\\.pdf"
      "LoopSkipOut.txt"    "Utf8IsbnIssn2025:%A/Alice"
      "LoopSkipOut.txt"    "MaxValidNumPages2025:NO_AUTHOR"
)
