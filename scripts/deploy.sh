#!/usr/bin/env bash
# GridPulse 360 - staged deployment.
# Usage: ./scripts/deploy.sh [org-alias]        (default alias: gridpulse)
# Stages 1-3 are required. Stages 4-5 are optional extras: if one fails the script warns and continues.
set -uo pipefail
ORG="${1:-gridpulse}"

run_stage () {   # $1 = title, $2 = manifest, $3 = required|optional, rest = extra flags
  local title="$1" manifest="$2" mode="$3"; shift 3
  echo; echo "==== $title"
  if sf project deploy start --target-org "$ORG" --manifest "manifest/$manifest" --wait 30 "$@"; then
    echo "OK: $title"
  elif [ "$mode" = "required" ]; then
    echo "FAILED: $title. Fix the error above and run the script again."; exit 1
  else
    echo "WARNING: $title did not deploy. The core app works without it; see docs/TROUBLESHOOTING.md."
  fi
}

run_stage "Stage 1/5  Data model, SLA metadata, layouts, tabs"        1-data-model.xml              required
run_stage "Stage 2/5  Apex, triggers, Lightning web component + tests" 2-code.xml                    required --test-level RunLocalTests
run_stage "Stage 3/5  Flows, approval, Control Room, app, permissions" 3-automation-and-ui.xml       required
echo; echo "==== Assigning GridPulse Admin permission set to you"
sf org assign permset --name GridPulse_Admin --target-org "$ORG" || echo "(already assigned)"
run_stage "Stage 4/5  Roles, matching rule, reports, dashboard"        4-org-setup-and-analytics.xml optional
echo "Waiting 60 s for the matching rule to activate..."; sleep 60
run_stage "Stage 5/5  Duplicate rule"                                  5-duplicate-rule.xml          optional

cat <<'NEXT'

Deployment finished. Next:
  1. Setup > Flows: activate the 5 GridPulse flows
  2. sf apex run --file scripts/apex/load-demo-data.apex    --target-org ORG
  3. sf apex run --file scripts/apex/create-demo-users.apex --target-org ORG
  4. sf apex run test --class-names GridPulseTests --class-names GridPulseFlowTests --result-format human --code-coverage --target-org ORG
NEXT
