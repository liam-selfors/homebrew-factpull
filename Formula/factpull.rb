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
  url "https://files.pythonhosted.org/packages/ee/7b/1e8dd6d1df12a44c3ee7471a42268f065b875d36ae9db5ee2b9cf8860646/factpull-0.1.0a7.tar.gz"
  sha256 "420ca267aa4e3771ad7143e637e92287c8ed1cad751ef51d99116e47749f69d4"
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
