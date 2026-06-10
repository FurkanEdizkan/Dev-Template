# AGENTS.md

Guidance for AI coding assistants (Claude Code, Cursor, Copilot, etc.) working
in this repository. Humans: see [CONTRIBUTING.md](CONTRIBUTING.md).

## The one rule that matters most

**Branch off `test`, open PRs into `test`. Never push to or PR into `main`.**
`main` is promoted from `test` automatically once CI is green. See
[docs/BRANCHING.md](docs/BRANCHING.md).

## Conventions (CI enforces these)

- **Conventional Branches**: name branches `<type>/<description>`, e.g.
  `feat/add-login`, `fix/null-crash`. Types: `feat`, `fix`, `docs`, `style`,
  `refactor`, `perf`, `test`, `build`, `ci`, `chore`, `revert`.
- **Conventional Commits**: PR titles follow
  [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).
  The PR title becomes the merge commit; the Commitlint workflow rejects
  non-conforming titles.
- **One logical change per PR.** Don't bundle unrelated refactors.
- **Tests travel with code.** Every behavior change needs a test; every bug fix
  needs a regression test.
- **Keep CI honest.** Build/test live in `scripts/ci.sh` (tool-agnostic — just
  shell). CI runs it on every push/PR, so run `bash scripts/ci.sh` locally before
  proposing a change. If it doesn't exist yet, `cp scripts/ci.sh.example
  scripts/ci.sh` and add the project's commands.

## Where things live

- Source code: _(describe the layout once the project takes shape)_
- Docs: [`docs/`](docs/) — branching model and setup.
- Static assets (logos, screenshots, diagrams): [`assets/`](assets/).
- CI / automation: [`.github/workflows/`](.github/workflows/).

## Before you say "done"

- [ ] Lint + tests pass locally.
- [ ] New/changed behavior is covered by tests.
- [ ] Branch name is a valid Conventional Branch.
- [ ] PR targets `test`; title is a valid Conventional Commit.
