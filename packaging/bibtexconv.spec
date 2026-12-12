Name: bibtexconv
Version: 2.2.7
Release: 1
Summary: BibTeX Converter
Group: Applications/Databases
License: GPL-3.0-or-later
URL: https://www.nntb.no/~dreibh/bibtexconv/
Source: https://www.nntb.no/~dreibh/bibtexconv/download/%{name}-%{version}.tar.xz

AutoReqProv: on
BuildRequires: bison
BuildRequires: cmake
BuildRequires: file
BuildRequires: flex
BuildRequires: gcc
BuildRequires: gcc-c++
BuildRequires: libcurl-devel
BuildRequires: libxml2
BuildRequires: openssl-devel
BuildRequires: poppler-utils
BuildRequires: python3
BuildRequires: util-linux
BuildRequires: zip
Requires: file
Requires: poppler-utils
Requires: util-linux
Requires: zip

%description
BibTeXConv is a BibTeX file converter that exports BibTeX entries to
other formats, including IETF XML references and custom template-based
text output (such as XHTML, Markdown, YAML, OpenDocument Text XML, or
plain text). Furthermore, it can check URLs (computing size, MIME type,
MD5 checksum, and PDF metadata) and verify ISBN and ISSN checksums.

This package also includes bibtexconv-odt for exporting BibTeX entries
directly to an OpenDocument Text (.odt) file using an ODT template
document.

%prep
%setup -q

%build
%cmake -DCMAKE_INSTALL_PREFIX=/usr
%cmake_build

%install
%cmake_install

# ====== Apply shebang fix for scripts ======================================
for directory in %{_bindir} \
                 %{_docdir}/bibtexconv/examples \
                 %{_docdir}/bibtexconv/examples/Images \
                 ; do
   find "%{buildroot}/$directory" -type f -exec sed -i \
      -e 's|^#!/usr/bin/env bash|#!/usr/bin/bash|' \
      -e 's|^#!/usr/bin/env python3|#!/usr/bin/python3|' \
      -e 's|^#!/usr/bin/env Rscript|#!/usr/bin/Rscript|' \
      {} +
done
# ===========================================================================

%check
%ctest --label-exclude network

%files
%{_bindir}/bibtexconv
%{_bindir}/bibtexconv-odt
%{_datadir}/bash-completion/completions/bibtexconv
%{_datadir}/bash-completion/completions/bibtexconv-odt
%{_mandir}/man1/bibtexconv.1.gz
%{_mandir}/man1/bibtexconv-odt.1.gz
%dir %attr(0755, root, root) %{_docdir}/bibtexconv
%dir %attr(0755, root, root) %{_docdir}/bibtexconv/examples
%dir %attr(0755, root, root) %{_docdir}/bibtexconv/examples/Images
%{_docdir}/bibtexconv/examples/authors.list
%{_docdir}/bibtexconv/examples/get-author-url
%{_docdir}/bibtexconv/examples/publication-list-treeview.js
%{_docdir}/bibtexconv/examples/ExampleReferences.bib
%{_docdir}/bibtexconv/examples/ODT-Template.odt
%{_docdir}/bibtexconv/examples/RSerPool.bib
%{_docdir}/bibtexconv/examples/md-example.export
%{_docdir}/bibtexconv/examples/odt-example.export
%{_docdir}/bibtexconv/examples/text-example.export
%{_docdir}/bibtexconv/examples/web-example1.export
%{_docdir}/bibtexconv/examples/web-example2.export
%{_docdir}/bibtexconv/examples/web-rserpool.export
%{_docdir}/bibtexconv/examples/yaml-example.export
%{_docdir}/bibtexconv/examples/Images/ListItem-Collapsed.dia
%{_docdir}/bibtexconv/examples/Images/ListItem-Collapsed.svg
%{_docdir}/bibtexconv/examples/Images/ListItem-Expanded.dia
%{_docdir}/bibtexconv/examples/Images/ListItem-Expanded.svg
%{_docdir}/bibtexconv/examples/Images/make-images


%package ietf2bibtex
Summary: Create BibTeX entries for IETF documents (RFCs and Internet-Drafts)
Requires: python3
Requires: python3-urllib3
Recommends: %{name} = %{version}-%{release}

%description ietf2bibtex
ietf2bibtex creates BibTeX entries for IETF documents (RFCs and
Internet-Drafts). The necessary metadata is automatically obtained from
online XML references and the actual documents.

%files ietf2bibtex
%{_bindir}/ietf2bibtex
%{_datadir}/bash-completion/completions/ietf2bibtex
%dir %attr(0755, root, root) %{_docdir}/bibtexconv
%dir %attr(0755, root, root) %{_docdir}/bibtexconv/examples
%{_docdir}/bibtexconv/examples/authors-fix.list
%{_mandir}/man1/ietf2bibtex.1.gz


%changelog
* Sat Dec 12 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.7-1
- New upstream release.
