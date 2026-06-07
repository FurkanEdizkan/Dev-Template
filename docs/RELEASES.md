# Releases

{{PROJECT_NAME}} releases are cut from **`main`**, which is only ever updated
through the automated `test → main` promotion PR (see
[BRANCHING.md](BRANCHING.md)). So "release" means: tag a green commit on `main`.

This template intentionally ships **no release workflow** — the right one
depends on your stack. This page describes the conventions and points you at how
to add automation when you want it.

## Versioning

Use [Semantic Versioning](https://semver.org/): `vMAJOR.MINOR.PATCH`.

- `feat:` commits since the last tag → bump **MINOR**.
- `fix:` commits → bump **PATCH**.
- A `BREAKING CHANGE:` footer or `!` in the type → bump **MAJOR**.

Pre-1.0, breaking changes may land in MINOR bumps; say so in the README.

> Prefer a date-based scheme while pre-1.0? A calver tag like
> `v{YYYY}.{M}.{D}-beta.{N}` (one counter per UTC day) keeps the cadence honest
> about a project's maturity. Pick one scheme and document it here.

## Cutting a release manually

```sh
git switch main
git pull
git tag -a v0.1.0 -m "Release v0.1.0"
git push origin v0.1.0
gh release create v0.1.0 --generate-notes
```

Update the `[Unreleased]` section of [CHANGELOG.md](../CHANGELOG.md) to the new
version as part of the release.

## Automating it

When you're ready, add a `release.yml` workflow triggered on tag push
(`on: push: tags: ['v*']`). Common building blocks by stack:

- **Node** — `npm publish` / [`changesets`](https://github.com/changesets/changesets),
  or [`semantic-release`](https://semantic-release.gitbook.io/).
- **Python** — build with `python -m build`, publish via
  [`pypa/gh-action-pypi-publish`](https://github.com/pypa/gh-action-pypi-publish)
  (use Trusted Publishing / OIDC, no long-lived token).
- **Go** — [GoReleaser](https://goreleaser.com/) for cross-platform archives +
  checksums + the GitHub Release.
- **Rust** — `cargo publish`, or
  [`cargo-dist`](https://github.com/axodotdev/cargo-dist) for binaries.
- **C++** — upload build artifacts (and packages) with
  [`softprops/action-gh-release`](https://github.com/softprops/action-gh-release).

Whatever you pick, generate notes from Conventional Commit history so `feat:` /
`fix:` land under clear headings.
