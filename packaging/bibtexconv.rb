class Bibtexconv < Formula
  desc "BibTeX Converter"
  homepage "https://www.nntb.no/~dreibh/bibtexconv/"
  url "https://www.nntb.no/~dreibh/bibtexconv/download/bibtexconv-2.2.6.tar.xz"
  sha256 "b3412c54bf0307c1188013ac0ebb464e1c335bba54973149dc64b55eab096c6e"
  license "GPL-3.0-or-later"

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "pkg-config" => :build

  depends_on "curl"
  depends_on "openssl@3"
  depends_on "poppler"
  depends_on "python@3.12"

  uses_from_macos "flex" => :build
  uses_from_macos "file-formula"
  uses_from_macos "zip"

  def install
    # Remove trailing /examples subdirectory added by upstream CMakeLists
    inreplace ["src/CMakeLists.txt", "src/Images/CMakeLists.txt"], "/examples", ""

    args = std_cmake_args + %W[
      -DCMAKE_MACOSX_RPATH=ON
      -DCMAKE_BUILD_WITH_INSTALL_RPATH=ON
      -DCMAKE_INSTALL_RPATH_USE_LINK_PATH=ON
      -DCMAKE_INSTALL_RPATH=#{rpath}
    ]

    system "cmake", "-S", ".", "-B", "build", *args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    inreplace bin/"ietf2bibtex",
              "#!/usr/bin/env python3",
              "#!#{Formula["python@3.12"].opt_bin}/python3.12"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/bibtexconv --version")
    assert_match version.to_s, shell_output("#{bin}/ietf2bibtex --version")

    system bin/"bibtexconv", doc/"ExampleReferences.bib",
           "--export-to-bibtex=#{testpath}/out.bib",
           "--non-interactive"
    assert_path_exists testpath/"out.bib"

    system bin/"bibtexconv-odt",
           doc/"ODT-Template.odt",
           testpath/"out.odt",
           doc/"ExampleReferences.bib",
           doc/"odt-example.export"
    assert_path_exists testpath/"out.odt"
  end
end
