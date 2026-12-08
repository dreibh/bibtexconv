Name: bibtexconv
Version: 2.2.6
Release: 1
Summary: BibTeX converter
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
BuildRequires: zip
Requires: file
Requires: poppler-utils
Requires: zip

%description
BibTeXConv is a BibTeX file converter which allows one to export BibTeX entries
to other formats, including customly defined text output. Furthermore, it
provides the possibility to check URLs (including MD5, size and MIME type
computations) and to verify ISBN and ISSN numbers.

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
Summary: Create BibTeX entry for IETF document (RFC or Internet Draft)
Requires: %{name} = %{version}-%{release}
Requires: python3
Requires: python3-urllib3

%description ietf2bibtex
ietf2bibtex creates a BibTeX entry for an IETF document (i.e. RFC or Internet
Draft). The necessary information is automatically obtained from online XML
references and the actual document.

%files ietf2bibtex
%{_bindir}/ietf2bibtex
%{_datadir}/bash-completion/completions/ietf2bibtex
%dir %attr(0755, root, root) %{_docdir}/bibtexconv
%dir %attr(0755, root, root) %{_docdir}/bibtexconv/examples
%{_docdir}/bibtexconv/examples/authors-fix.list
%{_mandir}/man1/ietf2bibtex.1.gz


%changelog
* Tue Dec 08 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.6-1
- New upstream release.
* Fri Oct 02 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.5-1
- New upstream release.
* Fri Jul 31 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.4-1
- New upstream release.
* Fri Jun 12 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.3-1
- New upstream release.
* Thu May 28 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.2-1
- New upstream release.
* Wed Apr 22 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.1-1
- New upstream release.
* Sun Apr 19 2026 Thomas Dreibholz <dreibh@simula.no> - 2.2.0-1
- New upstream release.
* Fri Apr 17 2026 Thomas Dreibholz <dreibh@simula.no> - 2.1.2-1
- New upstream release.
* Wed Feb 25 2026 Thomas Dreibholz <dreibh@simula.no> - 2.1.1-1
- New upstream release.
* Tue Dec 09 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.1.0-1
- New upstream release.
* Fri Oct 24 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.5-1
- New upstream release.
* Sun Sep 21 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.4-1
- New upstream release.
* Wed Jun 18 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.3
- New upstream release.
* Mon May 12 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.2
- New upstream release.
* Tue Apr 29 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.1
- New upstream release.
* Sun Apr 27 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 2.0.0
- New upstream release.
* Mon Apr 21 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.5
- New upstream release.
* Mon Mar 17 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.4
- New upstream release.
* Tue Mar 04 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.3
- New upstream release.
* Sun Mar 02 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.2
- New upstream release.
* Sun Mar 02 2025 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.1
- New upstream release.
* Fri Dec 13 2024 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.4.0
- New upstream release.
* Wed Dec 06 2023 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.3.6
- New upstream release.
* Thu Oct 05 2023 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.3.5
- New upstream release.
* Sun Jan 22 2023 Thomas Dreibholz <thomas.dreibholz@gmail.com> - 1.3.4
- New upstream release.
* Sun Sep 11 2022 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.3.3
- New upstream release.
* Mon Nov 29 2021 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.3.2
- New upstream release.
* Sun Nov 07 2021 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.3.1
- New upstream release.
* Tue Sep 07 2021 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.3.0
- New upstream release.
* Thu Apr 29 2021 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.2.0
- New upstream release.
* Sat Mar 06 2021 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.22
- New upstream release.
* Fri Nov 13 2020 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.21
- New upstream release.
* Fri Apr 24 2020 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.20
- New upstream release.
* Fri Feb 07 2020 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.19
- New upstream release.
* Wed Sep 11 2019 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.18
- New upstream release.
* Fri Aug 23 2019 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.17
- New upstream release.
* Wed Aug 07 2019 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.16
- New upstream release.
* Fri Jul 26 2019 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.15
- New upstream release.
* Tue May 21 2019 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.1.14
- New upstream release.
* Wed Nov 22 2017 Thomas Dreibholz <dreibh@iem.uni-due.de> - 1.0.0
- Initial RPM release
