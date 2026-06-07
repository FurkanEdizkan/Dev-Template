# Contributing to {{PROJECT_NAME}}

Thanks for your interest in {{PROJECT_NAME}}! This document explains how to set
up your environment, the branching model, and the rules we ask contributors to
follow.

## Code of conduct

By participating you agree to abide by our [Code of Conduct](CODE_OF_CONDUCT.md).
Be kind. Assume good faith.

## Getting started

```sh
git clone https://github.com/{{OWNER}}/{{PROJECT_SLUG}}.git
cd {{PROJECT_SLUG}}
git checkout test          # always branch off test, never main
git switch -c feat/my-thing

# Install dependencies and run the checks for your stack, e.g.:
#   Node:   npm install && npm test
#   Python: pip install -e ".[dev]" && pytest
#   Go:     go build ./... && go test ./...
#   Rust:   cargo build && cargo test
#   C++:    cmake -B build && cmake --build build && ctest --test-dir build
```

> Replace the commands above with the real ones for this project, and keep them
> in sync with `.github/workflows/ci.yml` so "green locally" means "green in CI".

## Branching model

{{PROJECT_NAME}} uses a **two-trunk** model.

```text
contributors  ->  feature/*  ->  PR into test  ->  CI green  ->  merged into test
                                                                       |
                                                          automated PR test -> main
                                                                       |
                                                                  CI green
                                                                       v
                                                                main (stable)
```

- **`main`** is the stable branch. Releases are tagged from `main`. **Never**
  open a PR directly into `main`.
- **`test`** is the integration branch. All contributor PRs target `test`.
- A GitHub workflow opens (or refreshes) a PR from `test` into `main` whenever
  CI on `test` is green. Maintainers review and merge that PR to ship.

See [docs/BRANCHING.md](docs/BRANCHING.md) for the full model and the
branch-protection settings maintainers must configure.

## Pull request workflow

1. Create a topic branch off `test`. Use prefixes: `feat/`, `fix/`, `docs/`,
   `refactor/`, `chore/`, `ci/`, `test/`, `perf/`.
2. Make your changes. Add or update tests.
3. Ensure the project's lint + test commands pass locally.
4. Push and open a PR **into `test`**. Fill out the PR template.
5. Address review feedback. CI must be green before merge.
6. Maintainers merge with a merge commit (not squash). Your PR title becomes the
   merge commit message, so it must follow Conventional Commits — and because
   every commit on your branch is preserved in history, write those cleanly and
   Conventionally too.

Read [docs/PR_GUIDELINES.md](docs/PR_GUIDELINES.md) for the full checklist.

## Commit messages

We follow [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).

Format:

```text
<type>(<scope>): <subject>

[optional body]

[optional footer(s)]
```

Allowed `type`s: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`,
`build`, `ci`, `chore`, `revert`.

The scope is optional and free-form — use the area of the codebase you touched
(`api`, `ui`, `core`, `deps`, `ci`, `docs`, …).

Examples:

- `feat(api): add pagination to the list endpoint`
- `fix(ui): crash on empty results list`
- `docs: clarify local setup steps`

Breaking changes use `!` and a `BREAKING CHANGE:` footer:

```text
feat(api)!: rename `path` field to `source`

BREAKING CHANGE: clients must update the field name.
```

PR titles are validated against `.commitlintrc.yaml` by the **Commitlint**
workflow.

## Testing

- Keep tests close to the code they cover.
- Prefer small, real fixtures over heavy mocks when verifying behavior.
- Add a regression test with every bug fix.

## Reporting bugs / requesting features

Use the GitHub issue templates. Include your OS, the project version or commit,
and clear reproduction steps.
