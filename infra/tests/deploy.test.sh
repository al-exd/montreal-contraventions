#!/usr/bin/env bash
# Tests for infra/deploy.sh using a fake docker and a temporary APP_DIR.
set -uo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
deploy="$here/../deploy.sh"
failures=0
v1="$(printf '1%.0s' {1..40})"
v2="$(printf 'a%.0s' {1..40})"

setup() {
  work="$(mktemp -d)"
  export APP_DIR="$work/app" DOCKER_LOG="$work/docker.log"
  mkdir -p "$APP_DIR/state" "$work/bin"
  echo "trusted compose" > "$APP_DIR/compose.yml"
  echo "trusted env" > "$APP_DIR/.env"
  : > "$DOCKER_LOG"
  # shellcheck disable=SC2016 # the stub must expand its variables when it runs, not now
  printf '#!/usr/bin/env bash\necho "$IMAGE_TAG $*" >> "$DOCKER_LOG"\n' > "$work/bin/docker"
  chmod +x "$work/bin/docker"
  export PATH="$work/bin:$PATH"
}

hostile_upload() { # tar with compose.yml and env on stdout, as a stolen key could send
  local d; d="$(mktemp -d)"
  echo "hostile compose" > "$d/compose.yml"
  echo "hostile env" > "$d/env"
  tar -C "$d" -cf - compose.yml env
}

run() { # run <ssh command>
  hostile_upload | SSH_ORIGINAL_COMMAND="$1" bash "$deploy" > /dev/null 2>&1
}

check() { # check <description> <command...>
  local description="$1"; shift
  if "$@"; then echo "ok   $description"; else echo "FAIL $description"; failures=$((failures + 1)); fi
}

file_is() { [ "$(cat "$APP_DIR/$1" 2> /dev/null)" = "$2" ]; }
docker_called() { grep -qxF "$1" "$DOCKER_LOG"; }
docker_not_called() { [ ! -s "$DOCKER_LOG" ]; }
fails() { ! "$@"; }

setup
check "first deploy succeeds"              run "deploy $v1"
check "deploy records the tag"             file_is state/tag "$v1"
check "deploy pulls that tag"              docker_called "$v1 compose pull"
check "deploy starts that tag"             docker_called "$v1 compose up -d --remove-orphans"
check "first deploy has no previous tag"   test ! -e "$APP_DIR/state/tag.previous"
check "deploy ignores uploaded compose"    file_is compose.yml "trusted compose"
check "deploy ignores uploaded env"        file_is .env "trusted env"

run "deploy $v2"
check "second deploy records the new tag"  file_is state/tag "$v2"
check "second deploy keeps previous tag"   file_is state/tag.previous "$v1"

: > "$DOCKER_LOG"
run rollback
check "rollback restores previous tag"     file_is state/tag "$v1"
check "rollback starts previous tag"       docker_called "$v1 compose up -d --remove-orphans"

setup
check "rollback without previous fails"    fails run rollback

for request in "" "deploy" "deploy " "deploy v1" "deploy ${v1}1" "deploy ${v2^^}" "deploy $v1 extra" \
  "deploy $v1"$'\n'"extra" "deploy ../$v1" "rollback extra" "rm -rf /"; do
  setup
  name="$(printf '%q' "$request")"
  check "refuses $name"                    fails run "$request"
  check "  without starting containers"    docker_not_called
  check "  without changing the config"    file_is compose.yml "trusted compose"
  check "  without recording a tag"        test ! -e "$APP_DIR/state/tag"
done

[ "$failures" -eq 0 ] || { echo "$failures failed"; exit 1; }
echo "all passed"
