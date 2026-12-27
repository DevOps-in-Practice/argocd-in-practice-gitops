#!/usr/bin/env bash
# Refuse a commit that would put a readable secret into Git.
#   1. A file named *.enc.yaml must really be encrypted by SOPS.
#   2. No other YAML file may contain a Kubernetes Secret.
set -euo pipefail

fail=0
while IFS= read -r -d '' file; do
  case "$file" in
    *.enc.yaml | *.enc.yml)
      if ! git show ":$file" | grep '^sops:' >/dev/null; then
        echo "BLOCKED  $file is named .enc.yaml but is not encrypted. Run: sops encrypt --in-place $file"
        fail=1
      fi
      ;;
    *.yaml | *.yml)
      if git show ":$file" | grep -E '^kind:[[:space:]]*Secret[[:space:]]*$' >/dev/null; then
        echo "BLOCKED  $file contains a plaintext Secret. Move it to a .enc.yaml file and encrypt it."
        fail=1
      fi
      ;;
  esac
done < <(git diff --cached --name-only --diff-filter=ACM -z)

exit "$fail"
