#!/usr/bin/env bash

# How to use:
# - bash ./scripts/util/data-seeding/create_org_users.sh "$ORG_ALIAS" "$EMAIL_ADDRESS"

ORG_ALIAS=$1
EMAIL_ADDRESS=$2

# Create QA user;
echo "🔵 Creating QA User at [$ORG_ALIAS] organization with [$EMAIL_ADDRESS] email..."
sf org create user \
  --target-org "$ORG_ALIAS" \
  --set-alias "$ORG_ALIAS-qa-user" \
  --definition-file "config/users/qa-user-def.json" \
  email="$EMAIL_ADDRESS" || true

# Create Integration user;
echo "🔵 Creating Integration User at [$ORG_ALIAS] organization with [$EMAIL_ADDRESS] email..."
sf org create user \
  --target-org "$ORG_ALIAS" \
  --set-alias "$ORG_ALIAS-int-user" \
  --definition-file "config/users/int-user-def.json" \
  email="$EMAIL_ADDRESS" || true
