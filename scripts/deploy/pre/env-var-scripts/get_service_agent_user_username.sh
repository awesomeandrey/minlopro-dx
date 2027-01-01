#!/usr/bin/env bash

# How to use:
# - bash ./scripts/deploy/pre/env-var-scripts/get_service_agent_user_username.sh
# - echo $ORG_ALIAS | bash ./scripts/deploy/pre/env-var-scripts/get_service_agent_user_username.sh

trap 'echo "null"' ERR
set -e

read -r -p "🔶 Enter target org alias: " targetOrgAlias

serviceAgentUserUsername=$(
  sf data query \
    --query "SELECT Username FROM User WHERE Alias = 'agent' LIMIT 1" \
    --target-org "$targetOrgAlias" \
    --json | jq -r '.result.records[0].Username'
)

echo "$serviceAgentUserUsername"
