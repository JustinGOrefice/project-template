#!/usr/bin/env bash
# Apply the repository settings and the "Protect main" ruleset to this clone's GitHub
# repository. Safe to re-run: it updates the ruleset in place when it already exists.
#
#   scripts/github-setup.sh
#
# Run it after the first push, so the default branch exists. Settings that GitHub
# refuses (rulesets and auto-merge on a private repository with a free plan, for
# example) are reported as warnings and the rest still apply.
set -euo pipefail

cd "$(git rev-parse --show-toplevel)"
command -v gh >/dev/null || { echo "error: gh is not installed" >&2; exit 1; }

repo="$(gh repo view --json nameWithOwner --jq .nameWithOwner)"
visibility="$(gh repo view --json visibility --jq .visibility)"
echo "Configuring $repo ($visibility)"

failed=0
step() {
  local what="$1"; shift
  local out
  if out="$("$@" 2>&1)"; then
    echo "  ok    $what"
  else
    echo "  FAIL  $what: $(head -n 1 <<<"$out")"
    failed=1
  fi
}

step "merge settings (squash or rebase, auto-merge, delete merged branches)" \
  gh api --method PATCH "repos/$repo" --silent \
    -F allow_squash_merge=true -F allow_merge_commit=false -F allow_rebase_merge=true \
    -F allow_auto_merge=true -F delete_branch_on_merge=true \
    -f squash_merge_commit_title=PR_TITLE -f squash_merge_commit_message=PR_BODY

step "Dependabot alerts" gh api --method PUT "repos/$repo/vulnerability-alerts" --silent
step "Dependabot security updates" gh api --method PUT "repos/$repo/automated-security-fixes" --silent

step "secret scanning and push protection" \
  gh api --method PATCH "repos/$repo" --silent --input - <<'EOF'
{"security_and_analysis": {"secret_scanning": {"status": "enabled"},
                           "secret_scanning_push_protection": {"status": "enabled"}}}
EOF

ruleset=.github/rulesets/protect-main.json
name="$(sed -n -E 's/^  "name": "(.*)",$/\1/p' "$ruleset")"
# On an error, gh still prints the error body to stdout, so keep the output only on success.
if ! id="$(gh api "repos/$repo/rulesets" --jq ".[] | select(.name == \"$name\") | .id" 2>/dev/null)"; then
  id=""
fi
if [[ -n "$id" ]]; then
  step "ruleset \"$name\" (update)" gh api --method PUT "repos/$repo/rulesets/$id" --silent --input "$ruleset"
else
  step "ruleset \"$name\" (create)" gh api --method POST "repos/$repo/rulesets" --silent --input "$ruleset"
fi

# GitHub can accept allow_auto_merge without turning it on, so read it back.
if [[ "$(gh api "repos/$repo" --jq .allow_auto_merge)" != "true" ]]; then
  echo "  FAIL  auto-merge is still off, so Dependabot updates won't merge themselves"
  failed=1
fi

if [[ $failed -ne 0 && "$visibility" != "PUBLIC" ]]; then
  cat <<'EOF'

Some settings were refused. On a private repository GitHub needs a paid plan for rulesets
and auto-merge (GitHub Pro or Team) and for secret scanning (Secret Protection). They
apply once the repository is public; re-run this script after changing visibility.
EOF
fi
exit $failed
