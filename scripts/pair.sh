#!/bin/sh
# Open the Zigbee network, wait for a device to join, report it, close the network.
# Used by `task pair`. The device itself still has to be put in pairing mode by hand.
set -u

SECONDS_OPEN=${1:-240}
BASE=zigbee2mqtt

sub() { docker compose exec -T mosquitto mosquitto_sub "$@" 2>/dev/null; }
pub() { docker compose exec -T mosquitto mosquitto_pub "$@"; }
field() { printf '%s\n' "$2" | sed -n "s/.*\"$1\":\"\([^\"]*\)\".*/\1/p"; }

case "$(sub -t "$BASE/bridge/state" -C 1 -W 5)" in
  *online*) ;;
  *) echo "Zigbee2MQTT is not running. Plug the dongle in and run 'task up' first." >&2; exit 1 ;;
esac

events=$(mktemp)
sub -t "$BASE/bridge/event" -W "$((SECONDS_OPEN + 10))" > "$events" &
listener=$!
cleanup() {
  pub -t "$BASE/bridge/request/permit_join" -m '{"time":0}' >/dev/null 2>&1
  kill "$listener" 2>/dev/null
  docker compose exec -T mosquitto pkill -f "$BASE/bridge/event" >/dev/null 2>&1
  rm -f "$events"
}
trap cleanup EXIT
trap 'exit 130' INT TERM

pub -t "$BASE/bridge/request/permit_join" -m "{\"time\":$SECONDS_OPEN}" || exit 1

cat <<MSG
The Zigbee network is open for $SECONDS_OPEN seconds.

Put the device in pairing mode now, close to the dongle:
  - a brand-new device: just power it on
  - the Third Reality bulb: switch it off and on 5 times in a row; it flashes
    several colors and then stays solid warm white

Waiting...
MSG

seen=0
waited=0
while [ "$waited" -lt "$SECONDS_OPEN" ]; do
  total=$(wc -l < "$events")
  if [ "$total" -gt "$seen" ]; then
    new=$(tail -n "+$((seen + 1))" "$events")
    seen=$total
    while IFS= read -r line; do
      name=$(field friendly_name "$line")
      case "$line" in
        *'"type":"device_joined"'*)
          echo "A device joined ($name). Reading what it can do..." ;;
        *'"status":"successful"'*)
          echo
          echo "Paired: $name ($(field vendor "$line") $(field model "$line"))"
          case "$line" in *'"supported":false'*)
            echo "Zigbee2MQTT does not know this model yet, so it may expose nothing." ;;
          esac
          case "$name" in 0x*)
            echo "It has no name yet. Give it a room-first name in the Zigbee2MQTT UI"
            echo "(http://localhost:8080) or in zigbee2mqtt/data/devices.yaml, then commit." ;;
          *)
            echo "It took its name from zigbee2mqtt/data/devices.yaml and is now in Home Assistant." ;;
          esac
          exit 0 ;;
        *'"status":"failed"'*)
          echo "The device joined but could not be read. Reset it and run 'task pair' again." >&2
          exit 1 ;;
        *'"type":"device_announce"'*)
          echo "$name is back online (it was already paired). Still waiting for a new device..." ;;
      esac
    done <<LINES
$new
LINES
  fi
  sleep 2
  waited=$((waited + 2))
done

echo "No device joined in $SECONDS_OPEN seconds. If the bulb never showed the color" >&2
echo "sequence, the reset did not register: try again with a steadier rhythm." >&2
exit 1
