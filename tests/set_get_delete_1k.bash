#!/usr/bin/env bash
set -eo pipefail; [[ $TRACE ]] && set -x

export JSONLITE_DATA_DIR="/tmp/jsonlite.data"
ITERATIONS=1000

# shellcheck source=../jsonlite.bash
source "$(dirname "${BASH_SOURCE[0]}")/../jsonlite.bash"

# jsonlite_drop exits the shell, so isolate it from the write loop.
(jsonlite_drop --force)

for ((i = 0; i < ITERATIONS; i++)); do
  IFS= read -r -n 128 random_string <&3 || break
  ID=$(jsonlite_set "{\"random\":\"$random_string\"}")
  jsonlite_get "$ID" > /dev/null
  jsonlite_delete "$ID"
done 3< <(LC_ALL=C tr -dc 'a-zA-Z0-9' </dev/urandom)

(jsonlite_drop --force)
