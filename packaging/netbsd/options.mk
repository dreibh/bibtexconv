# $NetBSD$

PKG_OPTIONS_VAR=		PKG_OPTIONS.bibtexconv
PKG_SUPPORTED_OPTIONS=		examples
PKG_OPTIONS_NONEMPTY_SETS=	modules
PKG_OPTIONS_SET.modules=	bibtexconv bibtexconv-odt ietf2bibtex
PKG_SUGGESTED_OPTIONS=		bibtexconv bibtexconv-odt ietf2bibtex examples

.include "../../mk/bsd.options.mk"

PLIST_VARS+=	bibtexconv bibtexconv-odt examples ietf2bibtex

.if !empty(PKG_OPTIONS:Mbibtexconv-odt) && empty(PKG_OPTIONS:Mbibtexconv)
PKG_FAIL_REASON+=	"The bibtexconv-odt option requires the bibtexconv option."
.endif

# ====== BibTeXConv =========================================================
.if !empty(PKG_OPTIONS:Mbibtexconv)
PLIST.bibtexconv=	yes
CMAKE_CONFIGURE_ARGS+=	-DWITH_BIBTEXCONV=ON
USE_TOOLS+=		bison flex
DEPENDS+=		poppler-utils-[0-9]*:../../print/poppler-utils
TEST_DEPENDS+=		libxml2-[0-9]*:../../textproc/libxml2
.  if empty(PKG_OPTIONS:Mbibtexconv-odt)
USE_TOOLS+=		bash:test
.  endif
.  include "../../www/curl/buildlink3.mk"
.  include "../../security/openssl/buildlink3.mk"
.  include "../../mk/pthread.buildlink3.mk"
.else
CMAKE_CONFIGURE_ARGS+=	-DWITH_BIBTEXCONV=OFF
.endif

# ====== BibTeXConv-ODT =====================================================
.if !empty(PKG_OPTIONS:Mbibtexconv-odt)
PLIST.bibtexconv-odt=	yes
CMAKE_CONFIGURE_ARGS+=	-DWITH_BIBTEXCONV_ODT=ON
USE_TOOLS+=		bash:run
REPLACE_BASH+=		src/bibtexconv-odt
DEPENDS+=		getopt-[0-9]*:../../misc/getopt
DEPENDS+=		zip-[0-9]*:../../archivers/zip
.else
CMAKE_CONFIGURE_ARGS+=	-DWITH_BIBTEXCONV_ODT=OFF
.endif

# ====== IETF2BibTeX ========================================================
.if !empty(PKG_OPTIONS:Mietf2bibtex)
PLIST.ietf2bibtex=	yes
CMAKE_CONFIGURE_ARGS+=	-DWITH_IETF2BIBTEX=ON
DEPENDS+=		${PYPKGPREFIX}-urllib3-[0-9]*:../../www/py-urllib3
.else
CMAKE_CONFIGURE_ARGS+=	-DWITH_IETF2BIBTEX=OFF
PYTHON_FOR_BUILD_ONLY=	test
CHECK_INTERPRETER_SKIP+=	share/examples/bibtexconv/get-author-url
.endif

# ====== Examples ===========================================================
.if !empty(PKG_OPTIONS:Mexamples)
PLIST.examples=		yes
CMAKE_CONFIGURE_ARGS+=	-DWITH_EXAMPLES=ON
.else
CMAKE_CONFIGURE_ARGS+=	-DWITH_EXAMPLES=OFF
.endif
