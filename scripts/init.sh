#!/usr/bin/env bash
#
# Dev-Template bootstrap.
#
# Turns this copy of the template into a real project:
#   1. asks for project metadata and which language stacks you want,
#   2. injects the matching .gitignore / CI / Dependabot blocks,
#   3. substitutes every {{PLACEHOLDER}} token,
#   4. swaps the template landing README for the project README, and
#   5. removes the template machinery (templates/, .template-marker, itself).
#
# Usage:
#   scripts/init.sh                 # interactive
#   scripts/init.sh --yes           # non-interactive; uses env vars / defaults
#
# Non-interactive env vars (all optional):
#   PROJECT_NAME PROJECT_SLUG PROJECT_DESCRIPTION OWNER AUTHOR
#   CONTACT_EMAIL YEAR STACKS  (STACKS = space-separated: node python go rust cpp)
#
set -euo pipefail

# --------------------------------------------------------------------------
# Locate repo root and guard
# --------------------------------------------------------------------------
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
cd "$ROOT"

if [ ! -f .template-marker ]; then
  echo "error: .template-marker not found in $ROOT" >&2
  echo "       This doesn't look like an uninitialized template (or init.sh already ran)." >&2
  exit 1
fi

ALL_STACKS="node python go rust cpp"
ASSUME_YES=0

while [ $# -gt 0 ]; do
  case "$1" in
    -y|--yes) ASSUME_YES=1 ;;
    -h|--help)
      sed -n '2,20p' "$0" | sed 's/^# \{0,1\}//'
      exit 0 ;;
    *) echo "error: unknown argument '$1' (try --help)" >&2; exit 2 ;;
  esac
  shift
done

# --------------------------------------------------------------------------
# Helpers
# --------------------------------------------------------------------------
# ask VAR "Question" "default"  — reads a value (or takes default under --yes)
ask() {
  local __var="$1" __q="$2" __def="${3:-}" __ans=""
  if [ "$ASSUME_YES" = "1" ]; then
    printf -v "$__var" '%s' "$__def"
    return
  fi
  if [ -n "$__def" ]; then
    read -r -p "  $__q [$__def]: " __ans || true
    printf -v "$__var" '%s' "${__ans:-$__def}"
  else
    read -r -p "  $__q: " __ans || true
    printf -v "$__var" '%s' "$__ans"
  fi
}

# yes/no prompt; returns 0 for yes. Defaults to "no" under --yes.
confirm() {
  local __q="$1" __ans=""
  [ "$ASSUME_YES" = "1" ] && return 1
  read -r -p "  $__q [y/N]: " __ans || true
  case "$__ans" in [yY]|[yY][eE][sS]) return 0 ;; *) return 1 ;; esac
}

slugify() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' \
    | sed -E 's/[^a-z0-9]+/-/g; s/^-+//; s/-+$//'
}

# Escape a string for safe use on the replacement side of sed (delimiter "/").
sed_escape() { printf '%s' "$1" | sed -e 's/[&/\\]/\\&/g'; }

# --------------------------------------------------------------------------
# Gather metadata
# --------------------------------------------------------------------------
remote_url="$(git config --get remote.origin.url 2>/dev/null || true)"
def_owner="$(printf '%s' "$remote_url" | sed -nE 's#.*[:/]([^/]+)/[^/]+(\.git)?$#\1#p')"
def_author="$(git config user.name 2>/dev/null || true)"
def_email="$(git config user.email 2>/dev/null || true)"
def_year="$(date +%Y)"
def_name="$(basename "$ROOT")"

echo
echo "Dev-Template bootstrap — answer a few questions (Enter accepts the default)."
echo

ask PROJECT_NAME        "Project name"            "${PROJECT_NAME:-$def_name}"
ask PROJECT_SLUG        "Repo slug (kebab-case)"  "${PROJECT_SLUG:-$(slugify "$PROJECT_NAME")}"
ask PROJECT_DESCRIPTION "One-line description"    "${PROJECT_DESCRIPTION:-A new project.}"
ask OWNER               "GitHub owner (user/org)" "${OWNER:-${def_owner:-your-org}}"
ask AUTHOR              "Author / copyright holder" "${AUTHOR:-${def_author:-$PROJECT_NAME contributors}}"
ask CONTACT_EMAIL       "Security/contact email"  "${CONTACT_EMAIL:-${def_email:-security@example.com}}"
ask YEAR                "Copyright year"          "${YEAR:-$def_year}"
ask STACK_INPUT         "Language stacks ($ALL_STACKS)" "${STACKS:-}"

# Validate + dedupe selected stacks.
SELECTED=""
for s in $STACK_INPUT; do
  case " $ALL_STACKS " in
    *" $s "*)
      case " $SELECTED " in *" $s "*) ;; *) SELECTED="$SELECTED $s" ;; esac ;;
    *) echo "  warning: unknown stack '$s' ignored (valid: $ALL_STACKS)" >&2 ;;
  esac
done
SELECTED="${SELECTED# }"

echo
echo "About to initialize:"
echo "  name        : $PROJECT_NAME"
echo "  slug        : $PROJECT_SLUG"
echo "  description : $PROJECT_DESCRIPTION"
echo "  owner       : $OWNER"
echo "  author      : $AUTHOR"
echo "  contact     : $CONTACT_EMAIL"
echo "  year        : $YEAR"
echo "  stacks      : ${SELECTED:-<none>}"
echo
if [ "$ASSUME_YES" != "1" ]; then
  confirm "Proceed?" || { echo "Aborted."; exit 0; }
fi

# --------------------------------------------------------------------------
# 1. Inject stack blocks at markers (BEFORE token substitution, so any token
#    inside a fragment is substituted in step 2).
# --------------------------------------------------------------------------
# Replace a marker line in $1 with the concatenation of the selected stack
# fragments found at $2/<stack>$3, and drop the marker's trailing comment block.
inject() {
  local target="$1" frag_dir="$2" ext="$3" marker="$4"
  local block tmp
  block="$(mktemp)"; tmp="$(mktemp)"
  for s in $SELECTED; do
    [ -f "$frag_dir/$s$ext" ] && cat "$frag_dir/$s$ext" >> "$block"
  done
  awk -v marker="$marker" -v blockfile="$block" '
    index($0, marker) {
      while ((getline line < blockfile) > 0) print line
      close(blockfile)
      skip = 1
      next
    }
    skip == 1 {
      if ($0 ~ /^[[:space:]]*#/ || $0 ~ /^[[:space:]]*$/) { next }
      skip = 0
    }
    { print }
  ' "$target" > "$tmp"
  mv "$tmp" "$target"
  rm -f "$block"
}

inject ".gitignore"               "templates/gitignore"  ""     "__STACK_IGNORES__"
inject ".github/workflows/ci.yml" "templates/ci"         ".yml" "__STACK_JOBS__"
inject ".github/dependabot.yml"   "templates/dependabot" ".yml" "__STACK_UPDATES__"

# --------------------------------------------------------------------------
# 2. Substitute {{PLACEHOLDER}} tokens across all text files (except this
#    script, which is excluded so it can't rewrite itself mid-run).
# --------------------------------------------------------------------------
sed_script="$(mktemp)"
{
  printf 's/{{PROJECT_NAME}}/%s/g\n'        "$(sed_escape "$PROJECT_NAME")"
  printf 's/{{PROJECT_SLUG}}/%s/g\n'        "$(sed_escape "$PROJECT_SLUG")"
  printf 's/{{PROJECT_DESCRIPTION}}/%s/g\n' "$(sed_escape "$PROJECT_DESCRIPTION")"
  printf 's/{{OWNER}}/%s/g\n'               "$(sed_escape "$OWNER")"
  printf 's/{{AUTHOR}}/%s/g\n'              "$(sed_escape "$AUTHOR")"
  printf 's/{{CONTACT_EMAIL}}/%s/g\n'       "$(sed_escape "$CONTACT_EMAIL")"
  printf 's/{{YEAR}}/%s/g\n'                "$(sed_escape "$YEAR")"
} > "$sed_script"

find . -type f \
  -not -path './.git/*' \
  -not -path './scripts/init.sh' \
  -not -name '*.png' -not -name '*.jpg' -not -name '*.jpeg' -not -name '*.gif' \
  -not -name '*.ico' -not -name '*.pdf' -not -name '*.zip' -not -name '*.gz' \
  -not -name '*.woff' -not -name '*.woff2' \
  -print0 | while IFS= read -r -d '' f; do
    sed -i -f "$sed_script" "$f"
  done
rm -f "$sed_script"

# --------------------------------------------------------------------------
# 3. Swap in the project README, then 4. remove template machinery.
# --------------------------------------------------------------------------
mv -f templates/README.project.md README.md
rm -rf templates
rm -f .template-marker

# --------------------------------------------------------------------------
# 5. Optional git steps + next-steps output.
# --------------------------------------------------------------------------
echo
echo "✓ Project initialized."
echo

made_test_branch=0
if [ "$ASSUME_YES" != "1" ] && command -v git >/dev/null 2>&1; then
  if confirm "Stage all files and create the initial commit on 'main'?"; then
    git add -A
    git commit -q -m "chore: initialize $PROJECT_SLUG from Dev-Template" || true
    if confirm "Create the 'test' branch from 'main' now?"; then
      git switch -c test 2>/dev/null || git checkout -b test
      git switch main 2>/dev/null || git checkout main
      made_test_branch=1
    fi
  fi
fi

# Clean up: remove this script (and scripts/ if it's now empty).
rm -f "$SCRIPT_DIR/init.sh"
rmdir "$SCRIPT_DIR" 2>/dev/null || true

cat <<EOF

Next steps — the two-trunk automation is INERT until these are done:

  1. Push 'main' and create the 'test' branch (PRs target 'test', never 'main'):
EOF
if [ "$made_test_branch" = "1" ]; then
  echo "       git push -u origin main"
  echo "       git push -u origin test"
else
  echo "       git add -A && git commit -m \"chore: initialize $PROJECT_SLUG\""
  echo "       git push -u origin main"
  echo "       git switch -c test && git push -u origin test"
fi
cat <<EOF

  2. Add the promotion token secret (Settings -> Secrets and variables -> Actions):
       Name:  PROMOTE_TOKEN
       Value: a fine-grained PAT with Contents:Read + Pull requests:Read/Write

  3. Protect 'main' (Settings -> Branches): require PR + CI, merge-commit only,
     restrict pushes to github-actions[bot].

  Full details: docs/BRANCHING.md

EOF
