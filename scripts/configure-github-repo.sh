#!/usr/bin/env bash
# Applies the standard GitHub configuration to one repository (app-hevy-insights ADR 0012).
# A template repository copies files, not settings: run this once for every new repository, and again
# after changing its visibility. Safe to run more than once.
#
# Usage: bash scripts/configure-github-repo.sh <owner/repo>
#   REQUIRED_CHECKS space-separated names of the CI jobs that must be green before merging
#                   (default: "build pit", the CI build and the PIT mutation testing job of the template)
#
# Needs the GitHub CLI logged in as an admin of the repository (gh auth status).
#
# On the GitHub Free plan:
#   - every repository: merge settings, Dependabot alerts and security updates;
#   - public repositories only: secret scanning with push protection, private vulnerability reporting,
#     CodeQL default setup, and the ruleset protecting the default branch.
set -euo pipefail

REPO="${1:-}"
REQUIRED_CHECKS="${REQUIRED_CHECKS:-build pit}"
GITHUB_ACTIONS_APP_ID=15368   # the GitHub Actions app, source of the required CI check
RULESET_NAME="protect-main"

if [[ ! "$REPO" =~ ^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$ ]]; then
    echo "usage: bash scripts/configure-github-repo.sh <owner/repo>" >&2
    exit 1
fi

VISIBILITY="$(gh api "repos/$REPO" -q .visibility)"
echo "== $REPO ($VISIBILITY)"

echo "- merge settings: delete branch after merge, auto-merge, update-branch button"
gh api -X PATCH "repos/$REPO" -F delete_branch_on_merge=true -F allow_auto_merge=true -F allow_update_branch=true \
    -q '"  delete_branch_on_merge=\(.delete_branch_on_merge) allow_auto_merge=\(.allow_auto_merge) allow_update_branch=\(.allow_update_branch)"'

echo "- Dependabot alerts and security updates"
gh api -X PUT "repos/$REPO/vulnerability-alerts" --silent
gh api -X PUT "repos/$REPO/automated-security-fixes" --silent

if [[ "$VISIBILITY" != "public" ]]; then
    echo "- private repository on GitHub Free: secret scanning, push protection, CodeQL, private vulnerability"
    echo "  reporting and branch rulesets are not available. Make it public (after a security check) and run"
    echo "  this script again to enable them."
    exit 0
fi

echo "- secret scanning with push protection"
gh api -X PATCH "repos/$REPO" \
    -f 'security_and_analysis[secret_scanning][status]=enabled' \
    -f 'security_and_analysis[secret_scanning_push_protection][status]=enabled' \
    -q '"  secret_scanning=\(.security_and_analysis.secret_scanning.status) push_protection=\(.security_and_analysis.secret_scanning_push_protection.status)"'

echo "- private vulnerability reporting"
gh api -X PUT "repos/$REPO/private-vulnerability-reporting" --silent

echo "- CodeQL default setup (extended queries)"
if ! gh api -X PATCH "repos/$REPO/code-scanning/default-setup" -f state=configured -f query_suite=extended --silent 2>/dev/null; then
    echo "  not enabled: CodeQL needs code in a supported language on the default branch. Run again after the first push."
fi

CHECKS_JSON=""
for check in $REQUIRED_CHECKS; do
    CHECKS_JSON+="${CHECKS_JSON:+, }{ \"context\": \"$check\", \"integration_id\": $GITHUB_ACTIONS_APP_ID }"
done

echo "- ruleset '$RULESET_NAME' on the default branch (PR only, checks '$REQUIRED_CHECKS' green, no force push, no deletion)"
RULESET="$(cat <<JSON
{
  "name": "$RULESET_NAME",
  "target": "branch",
  "enforcement": "active",
  "conditions": { "ref_name": { "include": ["~DEFAULT_BRANCH"], "exclude": [] } },
  "bypass_actors": [],
  "rules": [
    { "type": "deletion" },
    { "type": "non_fast_forward" },
    { "type": "pull_request", "parameters": {
        "required_approving_review_count": 0,
        "dismiss_stale_reviews_on_push": true,
        "require_code_owner_review": false,
        "require_last_push_approval": false,
        "required_review_thread_resolution": true } },
    { "type": "required_status_checks", "parameters": {
        "strict_required_status_checks_policy": false,
        "required_status_checks": [ $CHECKS_JSON ] } }
  ]
}
JSON
)"
EXISTING_ID="$(gh api "repos/$REPO/rulesets" -q ".[] | select(.name == \"$RULESET_NAME\") | .id")"
if [[ -n "$EXISTING_ID" ]]; then
    printf '%s' "$RULESET" | gh api -X PUT "repos/$REPO/rulesets/$EXISTING_ID" --input - -q '"  updated ruleset id=\(.id)"'
else
    printf '%s' "$RULESET" | gh api -X POST "repos/$REPO/rulesets" --input - -q '"  created ruleset id=\(.id)"'
fi

echo "== done"
