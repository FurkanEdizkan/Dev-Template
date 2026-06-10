# Contributing

Thanks for contributing! This document covers the branching model and the two
conventions we enforce. It applies to human and AI contributors alike (agents:
see also [AGENTS.md](AGENTS.md)).

## Getting started

```sh
git clone https://github.com/<owner>/<repo>.git
cd <repo>
git checkout test          # always branch off test, never main
git switch -c feat/my-thing
```

Run the project's checks before you push. Build/test live in a single
tool-agnostic entrypoint, `scripts/ci.sh`, which CI runs on every push/PR — so
running it locally reproduces CI exactly:

```sh
bash scripts/ci.sh
```

If the project hasn't created it yet, copy the reference and fill in your
commands (it's just shell — any language or layout):

```sh
cp scripts/ci.sh.example scripts/ci.sh
```

## Branching model — two trunks

```text
contributors -> feature/* -> PR into test -> CI green -> merged into test
                                                               |
                                                  automated PR test -> main
                                                               |
                                                          main (stable)
```

- **`main`** is stable; releases are tagged from it. **Never** PR directly into `main`.
- **`test`** is the integration branch. All contributor PRs target `test`.
- When CI on `test` is green, a workflow opens/refreshes a `test → main` PR for a
  maintainer to merge. See [docs/BRANCHING.md](docs/BRANCHING.md).

## The two conventions (enforced in CI)

### Conventional Branches

Name branches `<type>/<short-description>`, lowercase and hyphen-separated:

```text
feat/add-login   fix/null-crash   docs/clarify-setup   refactor/extract-client
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `build`,
`ci`, `chore`, `revert`.

### Conventional Commits

PR titles (and commits) follow
[Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/):

```text
<type>(<optional scope>): <subject>
```

Examples:

- `feat(api): add pagination to the list endpoint`
- `fix(ui): crash on empty results list`
- `docs: clarify local setup steps`

Breaking changes use `!` and a `BREAKING CHANGE:` footer. PR titles are validated
against [`.commitlintrc.yaml`](.commitlintrc.yaml) by the **Commitlint** workflow.

## Pull request workflow

1. Branch off `test` with a Conventional Branch name.
2. Make one logical change. Add or update tests.
3. Ensure lint + tests pass locally.
4. Open a PR **into `test`** with a Conventional Commit title. Fill out the template.
5. Get CI green and address review. Maintainers merge with a **merge commit**.
