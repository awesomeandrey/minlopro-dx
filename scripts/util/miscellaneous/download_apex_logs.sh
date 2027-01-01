#!/usr/bin/env bash

set -euo pipefail
IFS=$'\n\t'

source ./scripts/util/progress_bar.sh

# ------------------------------------------------------------------------------
# Script: download_apex_logs.sh
# Purpose: Query ApexLog by RequestIdentifier, print the result set as a table,
#          and download every matched ApexLog's body to build/<request id>.
# ------------------------------------------------------------------------------

log() { printf '[%(%Y-%m-%dT%H:%M:%S%z)T] %s\n' -1 "$*" >&2; }

die() { log "ERROR: $*"; exit 1; }

usage() {
  cat <<'EOF'
Apex log downloader

Queries ApexLog for a given RequestIdentifier, prints the result set as a
table, then downloads the log body of every matched record to build/<request id>.

Usage:
  ./scripts/util/miscellaneous/download_apex_logs.sh [options] <target-org-alias> <request-id>

Required:
  target-org-alias  Target Salesforce org alias to query
  request-id        ApexLog.RequestIdentifier value to filter on (e.g. TID:3461390000106107e6)

Options:
  -v, --api-version NN.N  Salesforce API version, must include the decimal (default: project's sourceApiVersion)
  -h, --help               Show this help and exit

Example:
  ./scripts/util/miscellaneous/download_apex_logs.sh myOrgAlias 'TID:3461390000106107e6'
EOF
}

# ---- Defaults ----
API_VERSION=""
POSITIONAL_ARGS=()

# ---- Parse args (options expected before the two positionals) ----
while [[ $# -gt 0 ]]; do
  case "$1" in
    -v|--api-version)
      API_VERSION="${2-}"; shift 2 ;;
    -h|--help)
      usage; exit 0 ;;
    --) # end of options
      shift; POSITIONAL_ARGS+=("$@"); break ;;
    -*)
      die "Unknown option: $1 (use --help)" ;;
    *)
      POSITIONAL_ARGS+=("$1"); shift ;;
  esac
done

[[ "${#POSITIONAL_ARGS[@]}" -ge 2 ]] \
  || { usage; die "Both <target-org-alias> and <request-id> are required."; }

TARGET_ORG_ALIAS="${POSITIONAL_ARGS[0]}"
REQUEST_ID="${POSITIONAL_ARGS[1]}"

[[ -n "$TARGET_ORG_ALIAS" ]] || { usage; die "<target-org-alias> is required."; }
[[ -n "$REQUEST_ID" ]] || { usage; die "<request-id> is required."; }

# ---- Resolve API version ----
API_VERSION=${API_VERSION:-$(bash ./scripts/util/get_project_api_version.sh)}
[[ "$API_VERSION" =~ ^[0-9]+(\.[0-9]+)?$ ]] \
  || die "--api-version must be a number like 67 or 67.0 (got: '$API_VERSION')"
[[ "$API_VERSION" == *.* ]] || API_VERSION="${API_VERSION}.0"

log "TARGET_ORG_ALIAS: $TARGET_ORG_ALIAS"
log "REQUEST_ID:       $REQUEST_ID"
log "API_VERSION:      $API_VERSION"

# Escape single quotes for safe SOQL string literal embedding
REQUEST_ID_ESCAPED="${REQUEST_ID//\'/\\\'}"

SOQL_QUERY="SELECT Id, LogLength, SystemModstamp, LogUser.Name, Status, Request, RequestIdentifier
FROM ApexLog
WHERE RequestIdentifier = '${REQUEST_ID_ESCAPED}'
ORDER BY StartTime ASC
LIMIT 100"

# ---- Run the query and print the result set as a table ----
log "Running query against [$TARGET_ORG_ALIAS]..."
echo "---"
echo "$SOQL_QUERY"
echo "---"
sf data query --target-org "$TARGET_ORG_ALIAS" --query "$SOQL_QUERY"
echo "---"

RESULTS_JSON=$(sf data query --target-org "$TARGET_ORG_ALIAS" --query "$SOQL_QUERY" --json)
TOTAL_SIZE=$(echo "$RESULTS_JSON" | jq -r '.result.totalSize')
if [[ "$TOTAL_SIZE" -eq 0 ]]; then
  log "No ApexLog records found for RequestIdentifier [$REQUEST_ID]. Nothing to download."
  exit 0
fi

mapfile -t LOG_IDS < <(echo "$RESULTS_JSON" | jq -r '.result.records[].Id // empty')
[[ "${#LOG_IDS[@]}" -gt 0 ]] \
  || die "Query matched $TOTAL_SIZE record(s) but none had an 'Id' field — include Id in the SELECT list."

# ---- Resolve org instance URL & access token ----
ORG_INFO_JSON=$(sf org display --target-org "$TARGET_ORG_ALIAS" --json)
INSTANCE_URL=$(echo "$ORG_INFO_JSON" | jq -r '.result.instanceUrl')
ACCESS_TOKEN=$(sf org auth show-access-token --target-org "$TARGET_ORG_ALIAS" --json | jq -r '.result.accessToken')

# ---- Output folder is always build/<request id> ----
OUTPUT_DIR="build/${REQUEST_ID}"
mkdir -p "$OUTPUT_DIR"

TOTAL_LOGS="${#LOG_IDS[@]}"
log "Downloading $TOTAL_LOGS ApexLog file(s) to [$OUTPUT_DIR]..."

counter=1
for log_id in "${LOG_IDS[@]}"; do
  progress_bar "$counter" "$TOTAL_LOGS"

  # https://developer.salesforce.com/docs/atlas.en-us.api_tooling.meta/api_tooling/intro_rest_resources.htm
  curl -s "${INSTANCE_URL}/services/data/v${API_VERSION}/tooling/sobjects/ApexLog/${log_id}/Body" \
    -H "Authorization: Bearer ${ACCESS_TOKEN}" \
    -o "${OUTPUT_DIR}/${log_id}.log"

  ((counter++))
done
echo

log "Done. Downloaded $TOTAL_LOGS ApexLog file(s) to [$OUTPUT_DIR]."
