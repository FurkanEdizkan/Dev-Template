# Setup checklist — do these, then delete this file

This file lists the **one-time, account-side setup** that can't be committed to
the repo. Work top to bottom; everything is specific to
`FurkanEdizkan/Dev-Template`. When you're done, delete this file (last step).

> Tip on ordering: do **step 5 (branch protection)** *last*. Once `main` is
> protected, removing this file is easiest done **before** you lock it down, or
> afterwards through a normal `test → main` PR.

---

## 1. Flag the repo as a template

This is what gives you the green **“Use this template”** button.

- **UI:** Settings → General → check **“Template repository”**.
- **CLI:**
  ```sh
  gh api -X PATCH repos/FurkanEdizkan/Dev-Template -F is_template=true
  ```

Verify:
```sh
gh api repos/FurkanEdizkan/Dev-Template --jq .is_template   # -> true
```

---

## 2. Create the `PROMOTE_TOKEN` secret

`promote-to-main.yml` opens the `test → main` PR using a **fine-grained PAT**,
not the default `GITHUB_TOKEN` (the default token can't open PRs when "Allow
GitHub Actions to create and approve pull requests" is off, and PRs it opens
don't trigger the required checks — so they'd never be mergeable).

1. Create the token: <https://github.com/settings/personal-access-tokens/new>
   - **Token name:** `dev-template-promote` (anything)
   - **Resource owner:** `FurkanEdizkan`
   - **Expiration:** your call (set a reminder to rotate)
   - **Repository access:** *Only select repositories* → **Dev-Template**
   - **Repository permissions:**
     - **Contents:** Read-only
     - **Pull requests:** Read and write
     - (*Metadata: Read-only* is added automatically)
   - Generate and copy the token.

2. Add it as a repository secret named exactly **`PROMOTE_TOKEN`**:
   - **UI:** Settings → Secrets and variables → Actions → **New repository secret**.
   - **CLI:**
     ```sh
     gh secret set PROMOTE_TOKEN -R FurkanEdizkan/Dev-Template
     # paste the token when prompted
     ```

Verify it exists:
```sh
gh secret list -R FurkanEdizkan/Dev-Template      # -> PROMOTE_TOKEN
```

---

## 3. Set the merge method to merge-commit only

The two-trunk model relies on merge commits (so every commit is preserved and
the promotion PR is traceable).

- Settings → General → **Pull Requests**:
  - [x] **Allow merge commits**
  - [ ] Allow squash merging  (turn **off**)
  - [ ] Allow rebase merging  (turn **off**)

---

## 4. (Optional) Enable Discussions

`.github/ISSUE_TEMPLATE/config.yml` links "Questions" to Discussions.

- Settings → General → Features → check **Discussions**.

If you'd rather not, delete the `contact_links` block in that file.

---

## 5. Protect `main` (do this last)

Settings → Branches → **Add branch protection rule** (or use Rulesets):

- **Branch name pattern:** `main`
- [x] **Require a pull request before merging**
  - Required approvals: **0** while you're the sole maintainer (otherwise you
    can't merge your own promotion PRs).
- [x] **Require status checks to pass before merging** — add these by name:
  - `Repo hygiene`
  - `Validate PR title`
  - *(In repos generated from this template, also add each stack job you enable,
    e.g. `Build & test (go)`.)*
- [ ] **Require linear history** — leave **off** (the model uses merge commits).
- [x] (Recommended) **Restrict who can push to matching branches** — allow only
  yourself (and `github-actions`), so `main` is effectively PR-only.

Optionally add the same rule to `test` (require PR + the two checks) so nothing
bypasses the `test → main` chain.

Full rationale: [`docs/BRANCHING.md`](docs/BRANCHING.md).

---

## 6. Smoke-test the promotion (optional but reassuring)

```sh
git switch test
git commit --allow-empty -m "chore: trigger promotion smoke test"
git push
```

Within a minute or two, the **“Promote test -> main”** workflow should open a
`chore(release): promote test to main` PR. Merge it (or close it) — that proves
`PROMOTE_TOKEN` and the automation work. Then you can drop the empty commit.

---

## 7. Delete this file

```sh
git rm NEXT_STEPS.md
git commit -m "chore: remove setup checklist"
git push
```

(If `main` is already protected, do this on `test` and let it promote, or via a
quick PR.)
