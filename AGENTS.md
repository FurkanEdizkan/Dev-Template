# AGENTS.md

Guidance for AI coding assistants (Claude Code, Cursor, Copilot, etc.) working
in **{{PROJECT_NAME}}**. Humans: see [CONTRIBUTING.md](CONTRIBUTING.md).

## The one rule that matters most

**Branch off `test`, open PRs into `test`. Never push to or PR into `main`.**
`main` is promoted from `test` automatically once CI is green. See
[docs/BRANCHING.md](docs/BRANCHING.md).

## Conventions

- **Commits & PR titles**: [Conventional Commits 1.0.0](https://www.conventionalcommits.org/en/v1.0.0/).
  The PR title becomes the merge commit, and the Commitlint workflow rejects
  non-conforming titles.
- **One logical change per PR.** Don't bundle unrelated refactors.
- **Tests travel with code.** Every behavior change needs a test; every bug fix
  needs a regression test.
- **Keep CI honest.** Run the project's lint + test commands before proposing a
  change; they should match `.github/workflows/ci.yml`.

## Where things live

- Source code: _(describe the layout once the project takes shape)_
- Docs: [`docs/`](docs/) — architecture, branching, PR guidelines, releases.
- Static assets (logos, screenshots, diagrams): [`assets/`](assets/).
- CI / automation: [`.github/workflows/`](.github/workflows/).

## Before you say "done"

- [ ] Lint + tests pass locally.
- [ ] New/changed behavior is covered by tests.
- [ ] Docs updated if user-facing behavior changed.
- [ ] PR targets `test`; title is a valid Conventional Commit.
