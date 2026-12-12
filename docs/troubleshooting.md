# Troubleshooting

## `task up` says "No Zigbee dongle found"

`task up` looks under `/dev/serial/by-id/` for a device whose name looks like a
Zigbee adapter. Run `task dongle` to see what it finds.

If your adapter is listed there under an unusual name, set its full path in `.env`:

```bash
ZIGBEE_DONGLE=/dev/serial/by-id/usb-...
```

## No serial device at all

1. Run `lsusb` with and without the dongle. No new line means a USB problem: try
   another port, directly on the PC.
2. If `lsusb` shows it but there is still no serial device, Ubuntu's `brltty` package
   (braille displays) may be grabbing it. Check with `sudo dmesg | grep -i brltty`;
   if it appears, `sudo apt remove brltty` and re-plug.

## Zigbee2MQTT stops or keeps restarting

After re-plugging the dongle, run `task restart -- zigbee2mqtt`, or `task up` to
recreate the container. Paired devices are kept.

Otherwise read `task logs -- zigbee2mqtt`. Usual causes: the wrong device picked as
dongle (check `task dongle`), or dongle firmware the `ember` adapter does not
support, which the [Sonoff web flasher](https://dongle.sonoff.tech/sonoff-dongle-flasher/)
can update.

## Bluetooth

Home Assistant does not load Bluetooth here, on purpose: without access to the PC's
adapter it only logs "Failed to force stop scanner" errors. To use it, add
`bluetooth:` to `homeassistant/config/configuration.yaml`, and this to the
`homeassistant` service in `docker-compose.yaml`:

```yaml
    volumes:
      - /run/dbus:/run/dbus:ro
    cap_add:
      - NET_ADMIN
      - NET_RAW
    security_opt:
      - apparmor:unconfined # Ubuntu's container AppArmor profile blocks D-Bus
```

## Home Assistant logs "Invalid color mode 'hs' received"

Harmless. The bulb sometimes reports its color in a format the Home Assistant light
does not list. Control keeps working.

## `task check` or `task apply` reports errors

The message names the file and line. Common causes are indentation, an automation
without `triggers` or `actions`, and an entity id that does not exist yet. Fix the
YAML and run `task check` again; nothing is restarted until it passes.

## A device shows as "unavailable" in Home Assistant

Zigbee2MQTT pings mains-powered devices and marks them offline when they do not
answer. For a bulb that almost always means it is switched off at the wall or the
lamp.

## `task up` did not create the account

It only does so on a brand-new setup, and only when `HA_USERNAME` and `HA_PASSWORD`
are set in `.env`. Run `task onboard` to see what it reports. Creating the account
in the browser at http://localhost:8123 always works.

## Forgot the Home Assistant password

List the users, set a new password, restart:

```bash
docker compose exec homeassistant hass --script auth -c /config list
docker compose exec homeassistant hass --script auth -c /config change_password USERNAME NEW_PASSWORD
task restart -- homeassistant
```

## The bulb does not join, or `task pair` times out

The bulb never entered pairing mode. A bulb remembers the network it was paired to,
so after `task prune` it ignores the new one until it is factory-reset.

1. Run `task pair`.
2. Keep the bulb close to the dongle and switch it off and on 5 times in a row.
3. Wait for the color sequence followed by solid warm white. No sequence means the
   reset did not register: repeat with a steadier rhythm.

A bulb that is already paired only reports "back online".

## A device pairs but shows as "unsupported"

Zigbee2MQTT does not know that model yet. Update with `task pull`, then `task up`.
