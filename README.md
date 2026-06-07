# Dev-Template

A batteries-included **GitHub repository template** for starting any project on a
solid footing: a two-trunk branching model with automated promotion, Conventional
Commits enforcement, a Code of Conduct, license, security policy, issue/PR
templates, Dependabot, CI, docs, and an assets folder — wired together and ready
to instantiate with one script.

> This README is the template's landing page. When you run `scripts/init.sh` it
> is **replaced** by your project's own README.

## Quick start

1. Click **“Use this template” → “Create a new repository”** on GitHub (or copy
   this folder into a fresh repo).
2. Clone your new repo and run the bootstrap script:

   ```sh
   ./scripts/init.sh
   ```

   It asks for your project name, owner, description, contact, year, and which
   language stacks you want, then:
   - injects the matching `.gitignore`, CI jobs, and Dependabot blocks,
   - replaces every `{{PLACEHOLDER}}` token,
   - swaps this landing page for your project README,
   - and deletes the template machinery (`templates/`, `.template-marker`, itself).

   Non-interactive? `STACKS="go node" OWNER=me ./scripts/init.sh --yes`.

3. Follow the printed **next steps** to finish wiring the automation (see
   [docs/BRANCHING.md](docs/BRANCHING.md)):
   - create and push the **`test`** branch,
   - add the **`PROMOTE_TOKEN`** repository secret,
   - turn on **branch protection** for `main`.

## What you get

### Branching — two trunks with automated promotion

- **`main`** is stable; releases are tagged from it. Nobody PRs into it directly.
- **`test`** is the integration branch; all contributor PRs target it.
- When CI on `test` is green, [`promote-to-main.yml`](.github/workflows/promote-to-main.yml)
  opens/refreshes a single `test → main` PR for a maintainer to merge.

### Governance & conventions

| File | Purpose |
| ---- | ------- |
| [`LICENSE`](LICENSE) | MIT (year + author filled at init) |
| [`CODE_OF_CONDUCT.md`](CODE_OF_CONDUCT.md) | Contributor Covenant 2.1 |
| [`CONTRIBUTING.md`](CONTRIBUTING.md) | Setup, branching, PR workflow |
| [`SECURITY.md`](SECURITY.md) | Private vulnerability reporting |
| [`CHANGELOG.md`](CHANGELOG.md) | Keep a Changelog + SemVer |
| [`AGENTS.md`](AGENTS.md) | Conventions for AI coding assistants |
| [`.commitlintrc.yaml`](.commitlintrc.yaml) | Conventional Commits rules |
| [`.editorconfig`](.editorconfig) / [`.gitattributes`](.gitattributes) | Consistent formatting & line endings |

### Automation (`.github/`)

- **`workflows/ci.yml`** — the single gating `CI` workflow: a language-agnostic
  hygiene job plus one build/test job per stack you pick.
- **`workflows/commitlint.yml`** — validates every PR title.
- **`workflows/promote-to-main.yml`** — the `test → main` promotion bot.
- **`dependabot.yml`**, **issue templates**, **PR template**.

### Docs & assets

- [`docs/`](docs/) — [Architecture](docs/ARCHITECTURE.md),
  [Branching](docs/BRANCHING.md), [PR guidelines](docs/PR_GUIDELINES.md),
  [Releases](docs/RELEASES.md).
- [`assets/`](assets/) — `logo/`, `screenshots/`, `diagrams/` with conventions.

## Supported stacks

`node` · `python` · `go` · `rust` · `cpp` — each contributes a `.gitignore`
section, a guarded CI job (stays green until you add its manifest), and a
Dependabot block. Pick any combination (or none) at init time.

## Repository layout

```text
.
├── .github/            workflows, issue/PR templates, dependabot
├── docs/               architecture, branching, PR guidelines, releases
├── assets/             logo / screenshots / diagrams
├── templates/          stack fragments + project README (removed by init.sh)
├── scripts/init.sh     the bootstrap script (removes itself when done)
├── LICENSE  CODE_OF_CONDUCT.md  CONTRIBUTING.md  SECURITY.md  CHANGELOG.md
└── .editorconfig  .gitattributes  .gitignore  .commitlintrc.yaml  AGENTS.md
```

## License

The template itself is offered under the [MIT License](LICENSE); your generated
project starts from the same license (swap it if you prefer another).
