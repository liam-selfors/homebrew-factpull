# Homebrew formula for Factpull, installed with
#
#   brew install liam-selfors/factpull/factpull
#
# It installs the downloaded sdist, whose checksum is pinned below, and its
# dependencies from PyPI (biform-dmt included) into a private virtual
# environment. .github/workflows/follow-pypi.yml moves `url` and `sha256`
# to each new PyPI release.
class Factpull < Formula
  desc "Pull facts from any source into a working, queryable data model"
  homepage "https://github.com/liam-selfors/factpull"
  url "https://files.pythonhosted.org/packages/4c/5f/6eef723b544a63c4fc20f8abf970a11337e0ea6cb6756c555803bab23087/factpull-0.1.0a9.tar.gz"
  sha256 "63195ef23c70100f81def9ccd4cb1f2e5cc7ee15590b0841f12463bd984adbb6"
  license "Apache-2.0"

  depends_on "python@3.14"

  def install
    python = formula_opt_bin("python@3.14")/"python3.14"
    system python, "-m", "venv", libexec
    system libexec/"bin/pip", "install", "--no-cache-dir", buildpath
    # biform-dmt requires psycopg[binary], whose bundled dylibs have too little
    # header room for Homebrew to relocate them. Only Postgres targets import
    # psycopg (lazily), so drop the binary build; DuckDB works without it.
    system libexec/"bin/pip", "uninstall", "--yes", "psycopg-binary"
    bin.install_symlink libexec/"bin/factpull"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/factpull --version")
    system bin/"factpull", "init"
    (testpath/"sources/people.csv").write("id,name\n1,Ada\n2,Grace\n")
    system bin/"factpull", "build"
    assert_match "2", shell_output("#{bin}/factpull query 'select count(*) from people'")
  end
end
