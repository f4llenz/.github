#!/usr/bin/env bash
# Apply the shared repository settings to one package repository. Templates do not copy settings,
# so run this once after creating a package from a template. Safe to run again.
#
#   bin/package-settings.sh f4llenz/laravel-example-go
set -euo pipefail
r=${1:?usage: $0 owner/repo}

gh api -X PATCH "repos/$r" --silent --input - <<'JSON'
{"allow_auto_merge": true, "delete_branch_on_merge": true, "has_wiki": false, "has_projects": false,
 "security_and_analysis": {"secret_scanning": {"status": "enabled"},
                           "secret_scanning_push_protection": {"status": "enabled"}}}
JSON
gh api -X PUT "repos/$r/vulnerability-alerts" --silent
gh api -X PUT "repos/$r/private-vulnerability-reporting" --silent
gh api -X PUT "repos/$r/immutable-releases" --silent
gh api -X PATCH "repos/$r/code-scanning/default-setup" -f state=configured --silent

# main: the CI gate job "test" must pass; admins (the owner) may push directly.
gh api -X PUT "repos/$r/branches/main/protection" --silent --input - <<'JSON'
{"required_status_checks": {"strict": false, "checks": [{"context": "test", "app_id": 15368}]},
 "enforce_admins": false, "required_pull_request_reviews": null, "restrictions": null,
 "allow_force_pushes": false, "allow_deletions": false}
JSON

# Release tags cannot be moved or deleted.
if ! gh api "repos/$r/rulesets" --jq '.[].name' | grep -qx 'release tags'; then
  gh api -X POST "repos/$r/rulesets" --silent --input - <<'JSON'
{"name": "release tags", "target": "tag", "enforcement": "active",
 "conditions": {"ref_name": {"include": ["refs/tags/v*"], "exclude": []}},
 "rules": [{"type": "deletion"}, {"type": "update"}, {"type": "non_fast_forward"}]}
JSON
fi
echo "settings applied to $r"
