# homebrew-factpull

Homebrew tap for [Factpull](https://github.com/liam-selfors/factpull): facts from any source, pulled into a working, queryable data model.

```
brew install liam-selfors/factpull/factpull
```

The formula installs the release's sdist from PyPI, checked against its pinned `sha256`, with its dependencies, into a private virtual environment. `psycopg-binary` (pulled in by biform-dmt) is left out because Homebrew can't relocate its bundled libraries, so Postgres targets aren't available from this install; DuckDB works as usual.

A scheduled workflow follows Factpull's releases on PyPI: when a newer sdist appears, it points the formula at it, installs and tests it on macOS, and commits the change.

Factpull is alpha software.
