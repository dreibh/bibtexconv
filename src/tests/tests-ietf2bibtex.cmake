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


# ====== Python bytecode compilation syntax check ===========================
ADD_CLI_TEST(
   NAME        ietf2bibtex-syntax
   LABELS      ietf2bibtex
   STAGE_FILES "${TEST_BIN_DIR}/ietf2bibtex"
   COMMAND     "${PYTHON3}" -m py_compile "ietf2bibtex"
)

# ====== CLI help (-h) ======================================================
ADD_CLI_TEST(
   NAME         ietf2bibtex-help-short
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" -h
   STDOUT_REGEX "Usage:"
)

# ====== CLI help (--help) ==================================================
ADD_CLI_TEST(
   NAME         ietf2bibtex-help-long
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" --help
   STDOUT_REGEX "Usage:"
)

# ====== CLI version (-v) ===================================================
ADD_CLI_TEST(
   NAME         ietf2bibtex-version-short
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" -v
   STDOUT_REGEX "^IETF2BibTeX ${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

# ====== CLI version (--version) ============================================
ADD_CLI_TEST(
   NAME         ietf2bibtex-version-long
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" --version
   STDOUT_REGEX "^IETF2BibTeX ${PROJECT_VERSION_MAJOR}\\.${PROJECT_VERSION_MINOR}\\.${PROJECT_VERSION_PATCH}"
)

# ====== Missing CLI arguments ==============================================
ADD_CLI_TEST(
   NAME          ietf2bibtex-no-args
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex"
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: No document specified!"
)

# ====== Options provided without any document name =========================
ADD_CLI_TEST(
   NAME          ietf2bibtex-options-without-document
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --quiet --no-authors-fix-file
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: No document specified!"
)

# ====== Invalid CLI option =================================================
ADD_CLI_TEST(
   NAME          ietf2bibtex-invalid-option
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --definitely-invalid-option
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR:"
)

# ====== Missing argument to -a / --authors-fix-file ========================
ADD_CLI_TEST(
   NAME          ietf2bibtex-missing-authors-fix-arg
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -a
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR:.*requires argument"
)

# ====== Unknown document identifier ========================================
ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-document-type
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" --no-authors-fix-file INVALIDDOC123
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type INVALIDDOC123!"
)

# ====== Bare numeric document identifier without RFC prefix ================
ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-numeric-document
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -n 5351
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type 5351!"
)

# ====== Non-numeric RFC identifier =========================================
ADD_CLI_TEST(
   NAME          ietf2bibtex-unknown-nonnumeric-rfc
   LABELS        ietf2bibtex
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -n RFCxyz
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Unknown document type RFCxyz!"
)

# ====== Bare 'RFC', 'rfc' and 'draft-' without identifier suffix ===========
ADD_CLI_TEST(
   NAME             ietf2bibtex-bare-rfc-and-draft-prefixes
   LABELS           ietf2bibtex
   COMMAND          "${TEST_BIN_DIR}/ietf2bibtex" -n RFC
   EXPECTED_EXIT    NONZERO
   COMMAND_2        "${TEST_BIN_DIR}/ietf2bibtex" -n rfc
   EXPECTED_EXIT_2  NONZERO
   COMMAND_3        "${TEST_BIN_DIR}/ietf2bibtex" -n draft-
   EXPECTED_EXIT_3  NONZERO
   STDOUT_NOT_REGEX "@TechReport"
   STDERR_REGEX
      "ERROR: Unknown document type RFC!"
      "ERROR: Unknown document type rfc!"
      "ERROR: Unknown document type draft-!"
)

# ====== Single blacklisted Internet-Draft skipped cleanly ==================
ADD_CLI_TEST(
   NAME         ietf2bibtex-blacklisted-document
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex" draft-ietf-rserpool-arch
   STDERR_REGEX "NOTE: draft-ietf-rserpool-arch is blacklisted"
)

# ====== Multiple blacklisted Internet-Drafts skipped without output ========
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

# ====== Option precedence (-n overrides earlier -a) ========================
ADD_CLI_TEST(
   NAME         ietf2bibtex-option-precedence-no-fix-overrides-file
   LABELS       ietf2bibtex
   COMMAND      "${TEST_BIN_DIR}/ietf2bibtex"
                -a nonexistent-authors-fix.list
                -n
                draft-ietf-rserpool-arch
   STDERR_REGEX "NOTE: draft-ietf-rserpool-arch is blacklisted"
)

# ====== Offline RFC parsing, categories, abstract cleanup & authors-fix ====
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_3
         "$<TARGET_FILE:bibtexconv>" "OfflineRFCs.bib"
         "--export-to-bibtex=OfflineRFCsChecked.bib"
         "--export-to-separate-xmls=offline-rfc."
         --non-interactive
      XMLLINT_FILES
         "offline-rfc.RFC9001.xml"
         "offline-rfc.RFC793.xml"
         "offline-rfc.RFC9003.xml"
   )
   SET(IETF_EXTRA_FILES
      "OfflineRFCsChecked.bib"
      "offline-rfc.RFC9001.xml"
      "offline-rfc.RFC793.xml"
      "offline-rfc.RFC9003.xml"
   )
ENDIF()
ADD_CLI_TEST(
   NAME   ietf2bibtex-offline-rfc-categories-abstract-and-authors-fix
   LABELS ietf2bibtex
   WRITE_FILES
      "custom-fix.list" [=[
# Comment line in authors-fix.list

"Jonathan B. Postel" "Jon Postel"
]=]
      "seed_rfc_cache.py" [=[
import hashlib
import os
import tempfile


def put(url, content):
    h = hashlib.sha256(url.encode("utf-8")).hexdigest()
    path = os.path.join(tempfile.gettempdir(), f"ietf2bibtex-{h}.data")
    data = content if isinstance(content, bytes) else content.encode("utf-8")
    with open(path, "wb") as fh:
        fh.write(data)


# 1) rfc9001: Standards Track, XML without <front>, abstract normalizations, date fixes
put(
    "https://datatracker.ietf.org/doc/rfc9001/bibtex/",
    "@techreport{rfc9001,\n"
    "   author = {Dr. Alice M Wonder and Professor Bob.Builder and carol D. Example},\n"
    "}\n",
)
put(
    "https://bib.ietf.org/public/rfc/bibxml/reference.RFC.9001.xml",
    "<?xml version='1.0' encoding='UTF-8'?>\n"
    "<reference anchor='RFC9001'>\n"
    "  <title>QUIC (Transport) - Security</title>\n"
    "  <author initials='A.' surname='Wonder' fullname='A. Wonder'/>\n"
    "  <author initials='B.' surname='Builder' fullname='B. Builder'/>\n"
    "  <author initials='C.' surname='Example' fullname='C. Example'/>\n"
    "  <author/>\n"
    "  <date day='1' month='April' year='2020'/>\n"
    "  <seriesInfo name='RFC' value='9001'/>\n"
    "  <seriesInfo name='DOI' value='10.17487/RFC9001'/>\n"
    "  <format type='TXT' target='http://www.rfc-editor.org/rfc/rfc9001.txt'/>\n"
    "  <abstract><t>See\tRFC 5351 and STD 68 (core) - i.e. fast,  e.g. safe [STANDARDS-TRACK]</t></abstract>\n"
    "</reference>\n",
)
put(
    "https://www.rfc-editor.org/rfc/rfc9001.txt",
    "Internet Engineering Task Force                                A. Wonder\n"
    "Request for Comments: 9001                                    B. Builder\n"
    "Category: Standards Track                                   May 25, 2021\n\n"
    "1.  Introduction\n",
)

# 2) RFC793: 3-digit zero-padding (0793), Experimental -> plain RFC, no <format>, non-int year
put("https://datatracker.ietf.org/doc/rfc793/bibtex/", "% empty datatracker\n")
put(
    "https://bib.ietf.org/public/rfc/bibxml/reference.RFC.0793.xml",
    "<?xml version='1.0' encoding='UTF-8'?>\n"
    "<reference anchor='RFC0793'>\n"
    "  <front>\n"
    "    <title>Transmission Control Protocol</title>\n"
    "    <author initials='J.' surname='Postel' fullname='J. Postel'/>\n"
    "    <date month='Sept' year='circa 1981'/>\n"
    "  </front>\n"
    "  <seriesInfo name='RFC' value='793'/>\n"
    "</reference>\n",
)
put(
    "https://www.rfc-editor.org/rfc/rfc793.txt",
    "Network Working Group                                 Jonathan B. Postel\n"
    "Request for Comments: 793                                 September 1981\n"
    "Category: Experimental                                             DARPA\n",
)

# 3) RFC9003: Informational category + missing date in .txt triggers WARNING
put("https://datatracker.ietf.org/doc/rfc9003/bibtex/", "")
put(
    "https://bib.ietf.org/public/rfc/bibxml/reference.RFC.9003.xml",
    "<?xml version='1.0' encoding='UTF-8'?>\n"
    "<reference anchor='RFC9003'>\n"
    "  <front>\n"
    "    <title>Undated Text Header RFC</title>\n"
    "    <author initials='C.' surname='Tester' fullname='Carol Tester'/>\n"
    "    <date month='June' year='2024'/>\n"
    "  </front>\n"
    "  <seriesInfo name='RFC' value='9003'/>\n"
    "</reference>\n",
)
put(
    "https://www.rfc-editor.org/rfc/rfc9003.txt",
    "Request for Comments: 9003                                     C. Tester\n"
    "Category: Informational                                             IETF\n"
    "No date line here.\n",
)
]=]
   COMMAND        "${PYTHON3}" "seed_rfc_cache.py"
   COMMAND_2      "${TEST_BIN_DIR}/ietf2bibtex"
                  -n -a "custom-fix.list" -q -w
                  -- draft-ietf-rserpool-arch rfc9001 RFC793 RFC9003
   OUTPUT_FILE_2  "OfflineRFCs.bib"
   STDERR_REGEX
      "NOTE: draft-ietf-rserpool-arch is blacklisted"
      "Using cached https://bib\\.ietf\\.org/public/rfc/bibxml/reference\\.RFC\\.9001\\.xml"
      "Fix: Year 2020 -> 2021"
      "Fix: Month 4 -> 5"
      "Fix: Day 1 -> 25"
      "NOTE: Using authors fix file custom-fix\\.list"
      "Fix\\(custom-fix\\.list\\): Jonathan B\\. Postel -> Jon Postel"
      "WARNING: Unable to find date of document RFC9003!"
   EXPECTED_FILES
      "OfflineRFCs.bib"
      ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "OfflineRFCs.bib" "author = \"Alice M\\. Wonder and Bob\\. Builder and Carol D\\. Example\""
      "OfflineRFCs.bib" "title = \"\\{QUIC~\\(Transport\\) -- Security\\}\",\n\ttype = \"Standards Track RFC\""
      "OfflineRFCs.bib" "doi = \"10\\.17487/RFC9001\""
      "OfflineRFCs.bib" "See RFC~5351 and STD~68~\\(core\\) -- i\\.e\\.\\\\ fast, e\\.g\\.\\\\ safe"
      "OfflineRFCs.bib" "url = \"https://www\\.rfc-editor\\.org/rfc/rfc9001\\.txt\""
      "OfflineRFCs.bib" "author = \"Jon Postel\""
      "OfflineRFCs.bib" "title = \"\\{Transmission Control Protocol\\}\",\n\ttype = \"RFC\""
      "OfflineRFCs.bib" "title = \"\\{Undated Text Header RFC\\}\",\n\ttype = \"Informational RFC\""
   FILE_NOT_REGEX_CHECKS
      "OfflineRFCs.bib" "STANDARDS-TRACK"
   ${IETF_EXTRA_ARGS}
)

# ====== Offline Internet-Draft resolution, TOC skip & Latin-1 authors ======
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_3
         "$<TARGET_FILE:bibtexconv>" "OfflineDrafts.bib"
         "--export-to-bibtex=OfflineDraftsChecked.bib"
         --non-interactive
   )
   SET(IETF_EXTRA_FILES "OfflineDraftsChecked.bib")
ENDIF()
ADD_CLI_TEST(
   NAME   ietf2bibtex-offline-internet-drafts-and-authors-section
   LABELS ietf2bibtex
   WRITE_FILES
      "seed_id_cache.py" [=[
import hashlib
import os
import tempfile


def put(url, content):
    h = hashlib.sha256(url.encode("utf-8")).hexdigest()
    path = os.path.join(tempfile.gettempdir(), f"ietf2bibtex-{h}.data")
    data = content if isinstance(content, bytes) else content.encode("utf-8")
    with open(path, "wb") as fh:
        fh.write(data)


# 1) Unversioned individual draft -> resolves -04, DD Month YYYY date, Latin-1 Authors' Addresses
put(
    "https://datatracker.ietf.org/doc/draft-smith-ind-test/99/bibtex/",
    "@techreport{smith-ind-test,\n"
    "   number = {draft-smith-ind-test-04},\n"
    "   author = {john M Smith and madonna and   },\n"
    "}\n",
)
put(
    "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-smith-ind-test-04.xml",
    "<?xml version='1.0' encoding='UTF-8'?>\n"
    "<reference anchor='I-D.smith-ind-test'>\n"
    "  <front>\n"
    "    <title>Individual Draft - Protocol (v4)</title>\n"
    "    <author initials='J. M.' surname='Smith' fullname='J. Smith'/>\n"
    "    <author initials='' surname='Madonna' fullname='Madonna'/>\n"
    "    <author initials='A.' surname='Extra' fullname='A. Extra'/>\n"
    "    <date day='10' month='February' year='2024'/>\n"
    "  </front>\n"
    "  <seriesInfo name='Internet-Draft' value='draft-smith-ind-test-04'/>\n"
    "  <format type='TXT' target='https://www.ietf.org/internet-drafts/draft-smith-ind-test-04.txt'/>\n"
    "</reference>\n",
)
txt_bytes = (
    b"Internet-Draft                                                  J. Smith\n"
    b"Intended status: Experimental                            15 March 2025\n\n"
    b"   9.  Authors' Addresses . . 5\n"
    b"   Arthur WrongFromTOC Extra\n\n"
    b"9.  Authors' Addresses\n\n"
    b"   Fran\xe7ois Helper\n"
    b"   Arthur Brian Extra, Ph.D.\n\n"
    b"10.  Full Copyright Statement\n\n"
    b"   Arthur VeryLongIgnoredAfterEndOfSection Extra\n"
)
put("https://tools.ietf.org/id/draft-smith-ind-test-04.txt", txt_bytes)

# 2) Versioned WG draft -> institution = IETF, fallback tools.ietf.org URL
put(
    "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-ietf-example-wg-02.xml",
    "<?xml version='1.0' encoding='UTF-8'?>\n"
    "<reference anchor='I-D.ietf-example-wg'>\n"
    "  <front>\n"
    "    <title>WG Draft Specification</title>\n"
    "    <author initials='E.' surname='Author' fullname='E. Author'/>\n"
    "    <date day='5' month='July' year='2025'/>\n"
    "  </front>\n"
    "  <seriesInfo name='Internet-Draft' value='draft-ietf-example-wg-02'/>\n"
    "</reference>\n",
)
put(
    "https://tools.ietf.org/id/draft-ietf-example-wg-02.txt",
    "Network Working Group                                        Emma Author\n"
    "Internet-Draft                                              July 5, 2025\n",
)
]=]
   COMMAND        "${PYTHON3}" "seed_id_cache.py"
   COMMAND_2      "${TEST_BIN_DIR}/ietf2bibtex" -w -n
                  draft-smith-ind-test draft-ietf-example-wg-02
   OUTPUT_FILE_2  "OfflineDrafts.bib"
   STDERR_REGEX
      "Latest version of draft-smith-ind-test is 04 => draft-smith-ind-test-04"
      "Fix: Year 2024 -> 2025"
      "Fix: Month 2 -> 3"
      "Fix: Day 10 -> 15"
   EXPECTED_FILES "OfflineDrafts.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "OfflineDrafts.bib" "@TechReport\\{ draft-smith-ind-test,"
      "OfflineDrafts.bib" "author = \"John M\\. Smith and Madonna and Arthur Brian Extra\""
      "OfflineDrafts.bib" "institution = \"IETF, Individual Submission\""
      "OfflineDrafts.bib" "number = \"draft-smith-ind-test-04\""
      "OfflineDrafts.bib" "url = \"https://tools\\.ietf\\.org/id/draft-smith-ind-test-04\\.txt\""
      "OfflineDrafts.bib" "@TechReport\\{ draft-ietf-example-wg-02,"
      "OfflineDrafts.bib" "author = \"Emma Author\""
      "OfflineDrafts.bib" "institution = \"IETF\""
   FILE_NOT_REGEX_CHECKS
      "OfflineDrafts.bib" "WrongFromTOC"
      "OfflineDrafts.bib" "IgnoredAfterEndOfSection"
   ${IETF_EXTRA_ARGS}
)

# ====== Offline XML error diagnostics (corrupt, no authors, '@' in author) =
ADD_CLI_TEST(
   NAME   ietf2bibtex-offline-xml-and-author-errors
   LABELS ietf2bibtex
   WRITE_FILES
      "seed_bad_xml.py" [=[
import hashlib
import os
import sys
import tempfile


def put(url, content):
    h = hashlib.sha256(url.encode("utf-8")).hexdigest()
    path = os.path.join(tempfile.gettempdir(), f"ietf2bibtex-{h}.data")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(content)


mode = sys.argv[1]
if mode == "setup":
    put(
        "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-corrupt-00.xml",
        "<reference><broken></reference>",
    )
    put(
        "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-noauthors-00.xml",
        "<?xml version='1.0'?><reference anchor='X'><front><title>T</title></front></reference>",
    )
    put(
        "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-emailauthor-00.xml",
        "<?xml version='1.0'?><reference anchor='X'><front><title>T</title>"
        "<author fullname='bad@example.org'/></front></reference>",
    )
]=]
   COMMAND         "${PYTHON3}" "seed_bad_xml.py" "setup"
   COMMAND_2       "${TEST_BIN_DIR}/ietf2bibtex" -q -n draft-test-corrupt-00
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "${TEST_BIN_DIR}/ietf2bibtex" -q -n draft-test-noauthors-00
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Failed to get XML information from .*draft-test-corrupt-00\\.xml:"
      "ERROR: It seems that the XML file .*draft-test-noauthors-00\\.xml does not exist\\. Wrong document name\\?"
)

# ====== Offline '@' author error, missing .txt, metadata & fix-dir errors ==
ADD_CLI_TEST(
   NAME      ietf2bibtex-offline-email-txt-metadata-and-fixdir-errors
   LABELS    ietf2bibtex
   MAKE_DIRS "not-a-fix-file.dir"
   WRITE_FILES
      "run_offline_failures.py" [=[
import hashlib
import os
import socket
import subprocess
import sys
import tempfile


def put(url, content):
    h = hashlib.sha256(url.encode("utf-8")).hexdigest()
    path = os.path.join(tempfile.gettempdir(), f"ietf2bibtex-{h}.data")
    with open(path, "w", encoding="utf-8") as fh:
        fh.write(content)


mode = sys.argv[1]
ietf2bibtex = sys.argv[2]

if mode == "email_and_missing_txt":
    put(
        "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-emailauthor-00.xml",
        "<?xml version='1.0'?><reference anchor='X'><front><title>T</title>"
        "<author fullname='bad@example.org'/></front></reference>",
    )
    missing_txt_url = "file://" + os.path.abspath("does-not-exist-rfc.txt")
    put(
        "https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-missingtxt-00.xml",
        "<?xml version='1.0'?><reference anchor='X'><front><title>T</title>"
        "<author fullname='Alice Smith'/><date year='2025'/></front>"
        f"<format type='TXT' target='{missing_txt_url}'/></reference>",
    )
    r1 = subprocess.run([ietf2bibtex, "-q", "-n", "draft-test-emailauthor-00"])
    r2 = subprocess.run([ietf2bibtex, "-q", "-n", "draft-test-missingtxt-00"])
    sys.exit(1 if (r1.returncode != 0 and r2.returncode != 0) else 0)

elif mode == "metadata_conn_refused":
    sock = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    sock.bind(("127.0.0.1", 0))
    port = sock.getsockname()[1]
    sock.close()
    env = dict(os.environ)
    env["https_proxy"] = f"http://127.0.0.1:{port}"
    env["HTTPS_PROXY"] = f"http://127.0.0.1:{port}"
    env["NO_PROXY"] = ""
    env["no_proxy"] = ""
    sys.exit(subprocess.call([ietf2bibtex, "-q", "-n", "draft-offline-unreachable"], env=env))
]=]
   COMMAND         "${PYTHON3}" "run_offline_failures.py" "email_and_missing_txt"
                   "${TEST_BIN_DIR}/ietf2bibtex"
   EXPECTED_EXIT   NONZERO
   COMMAND_2       "${PYTHON3}" "run_offline_failures.py" "metadata_conn_refused"
                   "${TEST_BIN_DIR}/ietf2bibtex"
   EXPECTED_EXIT_2 NONZERO
   COMMAND_3       "${PYTHON3}" -c
                   "import hashlib,os,tempfile,subprocess,sys
u='https://bib.ietf.org/public/rfc/bibxml3/reference.I-D.draft-test-fixdir-00.xml'
t='https://tools.ietf.org/id/draft-test-fixdir-00.txt'
for k,v in [(u,'<?xml version=\"1.0\"?><reference><front><title>T</title><author fullname=\"A. B\"/><date year=\"2025\"/></front><seriesInfo name=\"Internet-Draft\" value=\"draft-test-fixdir-00\"/></reference>'),(t,'July 5, 2025\\n')]:
 open(os.path.join(tempfile.gettempdir(),'ietf2bibtex-'+hashlib.sha256(k.encode()).hexdigest()+'.data'),'w').write(v)
sys.exit(subprocess.call([sys.argv[1],'-w','-q','-a','not-a-fix-file.dir','draft-test-fixdir-00']))"
                   "${TEST_BIN_DIR}/ietf2bibtex"
   EXPECTED_EXIT_3 NONZERO
   STDERR_REGEX
      "ERROR: Bad author entry in draft-test-emailauthor-00: bad@example\\.org"
      "ERROR: Failed to get document from file://.*does-not-exist-rfc\\.txt:"
      "ERROR: Failed to get metadata from https://datatracker\\.ietf\\.org/doc/draft-offline-unreachable/99/bibtex/:"
      "ERROR: Unable to load authors fix file"
)

# ====== Online RFC 5351 retrieval without authors-fix file =================
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "RFC5351.bib"
         "--export-to-separate-xmls=reference." --non-interactive
      XMLLINT_FILES "reference.RFC5351.xml"
   )
   SET(IETF_EXTRA_FILES "reference.RFC5351.xml")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-rfc5351-no-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet --no-authors-fix-file RFC5351
   OUTPUT_FILE       "RFC5351.bib"
   EXPECTED_FILES    "RFC5351.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "RFC5351.bib" "@TechReport\\{[ \t]*RFC5351,"
      "RFC5351.bib" "issn[ \t]*=[ \t]*\"2070-1721\""
      "RFC5351.bib" "institution[ \t]*=[ \t]*\"IETF\""
   ${IETF_EXTRA_ARGS}
)

# ====== Online quiet mode (-q) suppresses progress messages ================
ADD_CLI_TEST(
   NAME             ietf2bibtex-network-quiet-suppresses-progress
   LABELS           ietf2bibtex network
   RESOURCE_LOCK    ietf2bibtex-cache
   COMMAND          "${TEST_BIN_DIR}/ietf2bibtex" -q -n RFC5351
   OUTPUT_FILE      "RFC5351-quiet.bib"
   EXPECTED_FILES   "RFC5351-quiet.bib"
   STDERR_NOT_REGEX "(Fetching |Using cached |NOTE: Using authors fix file)"
)

# ====== Online RFC 5351 retrieval with explicit --authors-fix-file =========
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "RFC5351-fixed.bib"
         "--export-to-bibtex=RFC5351-reexported.bib" --non-interactive
   )
   SET(IETF_EXTRA_FILES "RFC5351-reexported.bib")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-rfc5351-authors-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --verbose
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     RFC5351
   OUTPUT_FILE       "RFC5351-fixed.bib"
   STDERR_REGEX      "NOTE: Using authors fix file"
   EXPECTED_FILES    "RFC5351-fixed.bib" ${IETF_EXTRA_FILES}
   ${IETF_EXTRA_ARGS}
)

# ====== Online default authors-fix.list auto-discovery in working dir ======
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "RFC5351-cwd.bib"
         "--export-to-bibtex=RFC5351-cwd-checked.bib" --non-interactive
   )
   SET(IETF_EXTRA_FILES "RFC5351-cwd-checked.bib")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-default-cwd-authors-fix
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   STAGE_FILES       "${TESTDATA_DIR}/CustomAuthorsFix.list"
   RENAME_FILES      "CustomAuthorsFix.list" "authors-fix.list"
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" -w RFC5351
   OUTPUT_FILE       "RFC5351-cwd.bib"
   STDERR_REGEX
      "NOTE: Using authors fix file authors-fix.list"
      "Fix\\(authors-fix\\.list\\):"
   EXPECTED_FILES    "RFC5351-cwd.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "RFC5351-cwd.bib" "Dreibholz-CustomUTF8"
   ${IETF_EXTRA_ARGS}
)

# ====== Online multiple RFC arguments (mixed case rfc5351 & RFC5352) =======
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "MultiRFC.bib"
         "--export-to-bibtex=MultiRFC-checked.bib" --non-interactive
   )
   SET(IETF_EXTRA_FILES "MultiRFC-checked.bib")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-multiple-rfcs
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     rfc5351 RFC5352
   OUTPUT_FILE       "MultiRFC.bib"
   EXPECTED_FILES    "MultiRFC.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "MultiRFC.bib" "@TechReport\\{[ \t]*RFC5351,"
      "MultiRFC.bib" "@TechReport\\{[ \t]*RFC5352,"
   ${IETF_EXTRA_ARGS}
)

# ====== Online unversioned Internet-Draft retrieval ========================
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "Draft.bib"
         "--export-to-bibtex=Draft-checked.bib" --non-interactive
   )
   SET(IETF_EXTRA_FILES "Draft-checked.bib")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-internet-draft
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" --quiet
                     --authors-fix-file "${EXAMPLES_DIR}/authors-fix.list"
                     draft-dreibholz-rserpool-delay
   OUTPUT_FILE       "Draft.bib"
   EXPECTED_FILES    "Draft.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "Draft.bib" "@TechReport\\{[ \t]*draft-dreibholz-rserpool-delay"
      "Draft.bib" "type[ \t]*=[ \t]*\"Internet Draft\""
   ${IETF_EXTRA_ARGS}
)

# ====== Online versioned Internet-Draft (-00) retrieval ====================
SET(IETF_EXTRA_ARGS)
SET(IETF_EXTRA_FILES)
IF (WITH_BIBTEXCONV)
   LIST(APPEND IETF_EXTRA_ARGS
      COMMAND_2
         "$<TARGET_FILE:bibtexconv>" "Draft00.bib"
         "--export-to-bibtex=Draft00-checked.bib" --non-interactive
   )
   SET(IETF_EXTRA_FILES "Draft00-checked.bib")
ENDIF()
ADD_CLI_TEST(
   NAME              ietf2bibtex-network-versioned-internet-draft
   LABELS            ietf2bibtex network
   RESOURCE_LOCK     ietf2bibtex-cache
   COMMAND           "${TEST_BIN_DIR}/ietf2bibtex" -q
                     -a "${EXAMPLES_DIR}/authors-fix.list"
                     draft-dreibholz-rserpool-delay-00
   OUTPUT_FILE       "Draft00.bib"
   EXPECTED_FILES    "Draft00.bib" ${IETF_EXTRA_FILES}
   FILE_REGEX_CHECKS
      "Draft00.bib" "@TechReport\\{[ \t]*draft-dreibholz-rserpool-delay-00,"
      "Draft00.bib" "type[ \t]*=[ \t]*\"Internet Draft\""
   ${IETF_EXTRA_ARGS}
)

# ====== Online nonexistent versioned Internet-Draft error ==================
ADD_CLI_TEST(
   NAME          ietf2bibtex-network-nonexistent-draft
   LABELS        ietf2bibtex network
   RESOURCE_LOCK ietf2bibtex-cache
   COMMAND       "${TEST_BIN_DIR}/ietf2bibtex" -q -n
                 draft-nonexistent-bibtexconv-test-00
   EXPECTED_EXIT NONZERO
   STDERR_REGEX  "ERROR: Failed to get XML information"
)

# ====== Online nonexistent --authors-fix-file error ========================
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

UNSET(IETF_EXTRA_ARGS)
UNSET(IETF_EXTRA_FILES)
