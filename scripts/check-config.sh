#!/bin/sh
# Validate the Home Assistant YAML inside the running container.
# Used by `task check` and by CI.
#
# check_config exits 0 even when it disables a broken automation, so the
# output is scanned for errors as well.
set -u

output=$(docker compose exec -T homeassistant \
  python -m homeassistant --script check_config -c /config 2>&1)
status=$?
printf '%s\n' "$output"

if [ "$status" -ne 0 ] || printf '%s\n' "$output" | grep -qE 'ERROR|Fatal error|Failed config|Incorrect config|Invalid config|\(partial\)'; then
  echo "Home Assistant configuration has errors." >&2
  exit 1
fi
echo "Home Assistant configuration is valid."
