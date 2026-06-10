<!-- Replace this README's content with your project's once you start building. -->

# <your project>

> One-line description of what this project does and who it's for.

[![CI](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)
[![Conventional Commits](https://img.shields.io/badge/Conventional%20Commits-1.0.0-yellow.svg)](https://www.conventionalcommits.org/en/v1.0.0/)
[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](LICENSE)

This repository started from a lean, clone-and-go template: simple CI, automated
`test → main` promotion, Dependabot, and a small set of conventions that work for
any stack and for both human and AI contributors. The template is tool-agnostic —
it assumes nothing about your language or layout, so it fits a single app, a
monorepo, backend + frontend, a desktop app, or a TUI equally well.

## Getting started

```sh
git clone https://github.com/<owner>/<repo>.git
cd <repo>
git checkout test                 # always branch off test, never main
git switch -c feat/my-first-thing # Conventional Branch name
```

Add your project in whatever language and layout you like. To wire up build/test,
copy the CI entrypoint and fill in your commands:

```sh
cp scripts/ci.sh.example scripts/ci.sh
# edit scripts/ci.sh — it's just shell: build, lint, and test your sub-projects
```

CI runs `scripts/ci.sh` on every push/PR (so **local == CI**). Until you add it,
CI is a green no-op — an empty repo passes with nothing to configure.

## How it works

- **Two branches.** `main` is stable; `test` is integration. You branch off
  `test` and open PRs into `test`. When CI on `test` is green, a workflow opens
  an automated PR promoting `test → main`. See [docs/BRANCHING.md](docs/BRANCHING.md).
- **Two rules, enforced in CI.**
  - **Conventional Commits** — PR titles are validated (the title becomes the
    merge commit). See [`.commitlintrc.yaml`](.commitlintrc.yaml).
  - **Conventional Branches** — branch names follow `<type>/<description>`
    (e.g. `feat/add-login`, `fix/null-crash`).
- **Repo hygiene** — CI rejects leftover merge-conflict markers.

## Contributing

Humans: see [CONTRIBUTING.md](CONTRIBUTING.md). AI agents: see [AGENTS.md](AGENTS.md).

## License

[MIT](LICENSE).
