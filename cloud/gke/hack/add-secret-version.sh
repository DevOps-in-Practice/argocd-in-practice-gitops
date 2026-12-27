#!/usr/bin/env bash
# Store a new random value as the next version of a Secret Manager secret.
# The value is generated here and sent straight to the API. It is never printed.
# Needs GCP_PROJECT and GOOGLE_OAUTH_ACCESS_TOKEN in the environment.
#   cloud/gke/hack/add-secret-version.sh orders-api-key
set -euo pipefail

secret="${1:?usage: add-secret-version.sh <secret name>}"

# 24 random bytes. The API wants the payload base64 encoded.
resp=$(curl -s -X POST \
  "https://secretmanager.googleapis.com/v1/projects/${GCP_PROJECT}/secrets/${secret}:addVersion" \
  -H "Authorization: Bearer ${GOOGLE_OAUTH_ACCESS_TOKEN}" \
  -H "Content-Type: application/json" \
  -d "{\"payload\": {\"data\": \"$(head -c 24 /dev/urandom | base64)\"}}")

if printf '%s' "$resp" | yq -p json -e '.name' >/dev/null 2>&1; then
  printf '%s' "$resp" | yq -p json '{"secret": (.name | sub(".*/secrets/", "") | sub("/versions/", " version ")), "state": .state}'
else
  printf '%s' "$resp" | yq -p json '.error.status + ": " + .error.message' >&2
  exit 1
fi
