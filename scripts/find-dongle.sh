#!/bin/sh
# Print the host path of the Zigbee dongle, or nothing when none is plugged in.
# Used by the Taskfile, so `task up` needs no manual setup.
#
# Order: ZIGBEE_DONGLE from .env if that path exists, then the first device
# under /dev/serial/by-id/ whose name looks like a Zigbee adapter. Other
# serial devices are never picked: set ZIGBEE_DONGLE in .env for an adapter
# with an unusual name.
set -u

if [ -n "${ZIGBEE_DONGLE:-}" ] && [ -e "$ZIGBEE_DONGLE" ]; then
  echo "$ZIGBEE_DONGLE"
  exit 0
fi

dir=/dev/serial/by-id
[ -d "$dir" ] || exit 0

match=$(ls "$dir" | grep -iE 'sonoff|zigbee|itead|silicon_labs|cp210|ch34|ch910|texas_instruments|cc25|cc26|conbee|nabu_casa|skyconnect' | head -n 1)
[ -n "$match" ] && echo "$dir/$match"
exit 0
