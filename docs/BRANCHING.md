# Branching model

This project uses a **two-trunk** model: a stable `main` and an integration
`test`. Contributors never touch `main` directly — it is promoted from `test`
automatically once CI is green.

```text
contributors  ->  feature/*  ->  PR into test  ->  CI green  ->  merged into test
                                                                       |
                                                          automated PR test -> main
                                                                       |
                                                                main (stable)
```

- **`main`** — stable. Releases are tagged from here. Never PR directly into it.
- **`test`** — integration. All contributor PRs target `test`.
- **`feature/*`** — short-lived topic branches off `test`, named as Conventional
  Branches (`feat/`, `fix/`, `docs/`, `refactor/`, `chore/`, `ci/`, `test/`,
  `perf/`, `style/`, `build/`, `revert/`).

When CI on `test` is green, [`promote-to-main.yml`](../.github/workflows/promote-to-main.yml)
opens (or refreshes) a single PR from `test` into `main`. Maintainers review and
merge it to ship.

---

## One-time maintainer setup

Three quick steps right after creating the repo — no tokens or secrets needed.

### 1. Create the `test` branch

The repo ships with `main` only. Create `test` from it and push:

```sh
git switch -c test
git push -u origin test
```

### 2. Allow Actions to open the promotion PR

The promotion workflow uses the built-in `GITHUB_TOKEN`. Enable it to open PRs:

**Settings → Actions → General → Workflow permissions →**
check **"Allow GitHub Actions to create and approve pull requests"**.

> Note: a PR opened by `GITHUB_TOKEN` does not re-trigger CI on the promotion PR
> itself — that's fine, because CI already passed on `test` before the workflow
> fired. So don't make CI a *required status check* on the promotion PR; rely on
> the `test` gate instead (next step).

### 3. Protect `main`

Under **Settings → Branches → Branch protection rules**, add a rule for `main`:

- [ ] **Require a pull request before merging.**
- [ ] **Allowed merge methods: Merge commit only** — disable Squash and Rebase,
      so every PR lands as a merge commit and history stays traceable.
- [ ] **Do not require linear history** — the model relies on merge commits.
- [ ] If you're the sole maintainer, **do not** require a separate reviewer —
      that would block you from merging your own promotion PRs.

Optionally add a rule on `test` (require PR + require the CI checks `Repo
hygiene`, `Conventional branch name`, `Build & test`, and `Validate PR title`)
so nothing bypasses the `test → main` chain.

---

## Day-to-day flow

```sh
git switch test
git pull
git switch -c feat/my-thing
# ...work...
git push -u origin feat/my-thing
gh pr create --base test        # never --base main
```

Maintainers merge green PRs into `test` with a merge commit; the promotion PR
picks the change up on the next green run.
