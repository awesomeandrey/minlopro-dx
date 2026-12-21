#!/usr/bin/env bash

# How to use:
# - bash ./scripts/util/data-seeding/create_org_users.sh "$ORG_ALIAS" "$EMAIL_ADDRESS" --qa-user --integration-user --service-agent

ORG_ALIAS=$1
EMAIL_ADDRESS=$2
shift 2

CREATE_QA=false
CREATE_INT=false
CREATE_SERVICE_AGENT=false
for arg in "$@"; do
  case "$arg" in
    --qa-user) CREATE_QA=true ;;
    --integration-user) CREATE_INT=true ;;
    --service-agent) CREATE_SERVICE_AGENT=true ;;
    *) echo "⚠️ Unknown flag: $arg" ;;
  esac
done

if [ "$CREATE_QA" = true ]; then
  # Create QA user;
  echo "🔵 Creating QA User at [$ORG_ALIAS] organization with [$EMAIL_ADDRESS] email..."
  sf org create user \
    --target-org "$ORG_ALIAS" \
    --set-alias "$ORG_ALIAS-qa-user" \
    --definition-file "config/users/qa-user-def.json" \
    email="$EMAIL_ADDRESS" || true
fi

if [ "$CREATE_INT" = true ]; then
  # Create Integration user;
  echo "🔵 Creating Integration User at [$ORG_ALIAS] organization with [$EMAIL_ADDRESS] email..."
  sf org create user \
    --target-org "$ORG_ALIAS" \
    --set-alias "$ORG_ALIAS-int-user" \
    --definition-file "config/users/int-user-def.json" \
    email="$EMAIL_ADDRESS" || true
fi

if [ "$CREATE_SERVICE_AGENT" = true ]; then
  # Create Service Agent user;
  echo "🔵 Creating Service Agent User at [$ORG_ALIAS] organization with [$EMAIL_ADDRESS] email..."
  sf org create user \
    --target-org "$ORG_ALIAS" \
    --set-alias "$ORG_ALIAS-service-agent-user" \
    --definition-file "config/users/service-agent-user-def.json" \
    email="$EMAIL_ADDRESS" || true
fi
