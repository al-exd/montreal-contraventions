#!/usr/bin/env bash
# Forced command of the CD deploy key (see infra/cloud-init.yml and ADR-0017).
# The client sends only "deploy <commit sha>" or "rollback". compose.yml and .env are owned by root and never
# accepted from the client: a compose file can mount the host's disk, which would make the deploy key a root key.
set -euo pipefail

cd "${APP_DIR:-/opt/app}"
request="${SSH_ORIGINAL_COMMAND:-}"

start_stack() {
  IMAGE_TAG="$(cat state/tag)"
  export IMAGE_TAG
  docker compose pull
  docker compose up -d --remove-orphans
}

if [[ "$request" =~ ^deploy\ ([0-9a-f]{40})$ ]]; then
  if [ -f state/tag ]; then
    cp state/tag state/tag.previous
  fi
  echo "${BASH_REMATCH[1]}" > state/tag
  start_stack
elif [ "$request" = rollback ]; then
  if [ ! -f state/tag.previous ]; then
    echo "no state/tag.previous: nothing to roll back to" >&2
    exit 1
  fi
  cp state/tag.previous state/tag
  start_stack
else
  echo "unsupported request" >&2
  exit 2
fi
