# $NetBSD$

DISTNAME=	bibtexconv-2.2.7
CATEGORIES=	converters
MASTER_SITES=	https://www.nntb.no/~dreibh/bibtexconv/download/
EXTRACT_SUFX=	.tar.xz

MAINTAINER=	thomas.dreibholz@gmail.com
HOMEPAGE=	https://www.nntb.no/~dreibh/bibtexconv/
COMMENT=	BibTeX Converter
LICENSE=	gnu-gpl-v3

USE_LANGUAGES=	c c++

CMAKE_CONFIGURE_ARGS+=	-DCMAKE_INSTALL_DOCDIR=${PREFIX}/share/examples/bibtexconv
CMAKE_CONFIGURE_ARGS+=	-DBUILD_TESTING=OFF

REPLACE_PYTHON+=	src/get-author-url
REPLACE_PYTHON+=	src/ietf2bibtex
REPLACE_PYTHON+=	src/tests/with-http-server.py

SUBST_CLASSES+=		examples
SUBST_STAGE.examples=	pre-configure
SUBST_MESSAGE.examples=	Fixing examples installation directory.
SUBST_FILES.examples=	src/CMakeLists.txt src/Images/CMakeLists.txt
SUBST_SED.examples=	-e 's|/examples||'

.include "options.mk"

do-test:
	cd ${WRKSRC} && \
	${SETENV} ${CONFIGURE_ENV} cmake \
		-B ${CMAKE_BUILD_DIR} \
		-DBUILD_TESTING=ON \
		-DPYTHON3=${PYTHONBIN} && \
	${SETENV} ${TEST_ENV} ctest \
		--test-dir ${CMAKE_BUILD_DIR} \
		--output-on-failure -LE network

.include "../../devel/cmake/build.mk"
.include "../../lang/python/application.mk"
.include "../../mk/bsd.pkg.mk"
