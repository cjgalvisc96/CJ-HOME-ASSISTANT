#!/bin/sh
# Check that the whole lab is set up and working. Run it with `task verify`,
# which passes the detected dongle in DONGLE.
# Prints one line per check; exits 1 if any check fails. Warnings do not fail.
set -u

fails=0
warns=0
ok()   { printf '  ok    %s\n' "$1"; }
warn() { printf '  WARN  %s\n' "$1"; warns=$((warns + 1)); }
fail() { printf '  FAIL  %s\n' "$1"; fails=$((fails + 1)); }
section() { printf '\n%s\n' "$1"; }

running() { [ "$(docker inspect -f '{{.State.Running}}' "$1" 2>/dev/null)" = "true" ]; }
sub() { docker compose exec -T mosquitto mosquitto_sub -t "$1" -C 1 -W 5 2>/dev/null; }
# JSON is parsed with the Python inside the Home Assistant container.
py() { docker compose exec -T -w / homeassistant python3 -c "$1" 2>/dev/null; }

section "Containers"
for name in mosquitto homeassistant; do
  if running "$name"; then ok "$name is running"; else fail "$name is not running (run 'task up')"; fi
done
dongle=${DONGLE:-}
if running zigbee2mqtt; then
  ok "zigbee2mqtt is running"
  z2m=1
elif [ -z "$dongle" ]; then
  warn "zigbee2mqtt is not running: no Zigbee dongle found (plug it in, then 'task up')"
  z2m=0
else
  fail "zigbee2mqtt is not running although a dongle is plugged in (see 'task logs -- zigbee2mqtt')"
  z2m=0
fi

section "MQTT broker"
if running mosquitto; then
  got=$(docker compose exec -T mosquitto sh -c \
    'mosquitto_sub -t verify/ping -C 1 -W 5 & sleep 1; mosquitto_pub -t verify/ping -m pong; wait' 2>/dev/null)
  if [ "$got" = "pong" ]; then ok "a message goes through the broker"; else fail "the broker does not pass messages"; fi
else
  fail "skipped: mosquitto is not running"
fi

section "Home Assistant"
if running homeassistant; then
  code=$(curl -s -o /dev/null -w '%{http_code}' http://localhost:8123/ || true)
  case "$code" in
    200|302) ok "answers at http://localhost:8123" ;;
    *) fail "does not answer at http://localhost:8123 (HTTP $code); it may still be starting" ;;
  esac

  if curl -s http://localhost:8123/api/onboarding | grep -q '"done":false'; then
    fail "no account yet: set HA_PASSWORD in .env and run 'task onboard', or create it in the browser"
  else
    ok "account exists"
  fi

  entries=$(py "
import json
print(' '.join(e['domain'] for e in json.load(open('/config/.storage/core.config_entries'))['data']['entries'] if not e.get('disabled_by')))")
  case " $entries " in
    *" mqtt "*) ok "MQTT integration is set up" ;;
    *) fail "MQTT integration is missing: add it in Settings > Devices & services (broker localhost, port 1883)" ;;
  esac
  case " $entries " in
    *" bluetooth "*) warn "Bluetooth integration is enabled and will log errors: disable it in Settings > Devices & services" ;;
  esac

  if task check >/dev/null 2>&1; then
    ok "YAML configuration is valid"
  else
    fail "YAML configuration has errors (run 'task check' for details)"
  fi

  errors=$(docker compose logs --since 10m homeassistant 2>&1 | grep -c ' ERROR ')
  if [ "$errors" -eq 0 ]; then ok "no errors logged in the last 10 minutes"
  else warn "$errors errors logged in the last 10 minutes (see 'task logs -- homeassistant')"; fi
else
  fail "skipped: homeassistant is not running"
fi

section "Zigbee"
if [ "$z2m" -eq 1 ]; then
  ok "dongle: ${dongle:-not found}"
  case "$(sub zigbee2mqtt/bridge/state)" in
    *online*) ok "Zigbee2MQTT is connected to the dongle and the broker" ;;
    *) fail "Zigbee2MQTT is not online (see 'task logs -- zigbee2mqtt')" ;;
  esac

  devices=$(sub zigbee2mqtt/bridge/devices | py "
import json, sys
for d in json.load(sys.stdin):
    if d['type'] != 'Coordinator':
        print(d['ieee_address'], d['friendly_name'], 'yes' if d.get('supported') else 'no', d.get('interview_state'))")
  if [ -z "$devices" ]; then
    warn "no devices paired yet (run 'task pair')"
  else
    echo "$devices" | while read -r ieee name supported interview; do
      [ "$interview" = "SUCCESSFUL" ] || echo "  WARN  $name joined but was not fully read: pair it again"
      [ "$supported" = "yes" ] || echo "  WARN  $name is a model Zigbee2MQTT does not know"
      case "$(sub "zigbee2mqtt/$name/availability")" in
        *online*) echo "  ok    $name is paired and online" ;;
        *offline*) echo "  WARN  $name is paired but offline: is it powered?" ;;
        *) echo "  ok    $name is paired" ;;
      esac
    done
  fi

  # Devices declared in devices.yaml that have not joined the network.
  for ieee in $(grep -oE "^'?0x[0-9a-fA-F]{16}" zigbee2mqtt/data/devices.yaml 2>/dev/null | tr -d "'"); do
    case "$devices" in
      *"$ieee"*) ;;
      *) warn "$ieee is listed in devices.yaml but not paired (run 'task pair')" ;;
    esac
  done

  if running homeassistant; then
    bridge=$(py "
import json
print(any(d['name'] == 'Zigbee2MQTT Bridge' for d in json.load(open('/config/.storage/core.device_registry'))['data']['devices']))")
    if [ "$bridge" = "True" ]; then ok "Home Assistant sees Zigbee2MQTT"
    else fail "Home Assistant does not see Zigbee2MQTT over MQTT"; fi
  fi

  errors=$(docker compose logs --since 10m zigbee2mqtt 2>&1 | grep -c '] error:')
  if [ "$errors" -eq 0 ]; then ok "no errors logged in the last 10 minutes"
  else warn "$errors errors logged in the last 10 minutes (see 'task logs -- zigbee2mqtt')"; fi
else
  warn "skipped: Zigbee2MQTT is not running"
fi

section "Private files"
leaked=0
for f in .env homeassistant/config/secrets.yaml homeassistant/config/.storage/auth zigbee2mqtt/data/configuration.yaml; do
  git check-ignore -q "$f" 2>/dev/null || { fail "$f is not git-ignored"; leaked=1; }
done
[ "$leaked" -eq 0 ] && ok "secrets and runtime files are git-ignored"

echo
if [ "$fails" -gt 0 ]; then
  echo "Result: $fails check(s) failed."
  exit 1
fi
echo "Result: everything works."
