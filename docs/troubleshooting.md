# Troubleshooting

## `task up` fails with "no such file or directory" for the dongle

`.env` still has the placeholder path, or the dongle is unplugged. Run `task dongle`
and put the path it prints into `.env` as `ZIGBEE_DONGLE`.

## `task dongle` shows nothing

1. Run `lsusb` with and without the dongle. No new line means a USB problem: try
   another port, directly on the PC.
2. If `lsusb` shows it but there is still no serial device, Ubuntu's `brltty` package
   (braille displays) may be grabbing it. Check with `sudo dmesg | grep -i brltty`;
   if it appears, `sudo apt remove brltty` and re-plug.

## Zigbee2MQTT stops after re-plugging the dongle

```bash
task restart -- zigbee2mqtt
```

If that is not enough, `task up` recreates the container. Paired devices are kept.

## Zigbee2MQTT keeps restarting

Read `task logs -- zigbee2mqtt`. Usual causes: a wrong `ZIGBEE_DONGLE` path, or
dongle firmware the `ember` adapter does not support. Firmware can be updated with
the [Sonoff web flasher](https://dongle.sonoff.tech/sonoff-dongle-flasher/).

## Home Assistant logs "Failed to force stop scanner"

That is the Bluetooth integration, which Home Assistant sets up by itself when it
sees the PC's adapter. Disable it: Settings > Devices & services > Bluetooth >
three-dot menu > **Disable**. Deleting it does not help, it gets rediscovered.

To make Bluetooth work instead, add this to the `homeassistant` service:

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

## Forgot the Home Assistant password

List the users, set a new password, restart:

```bash
docker compose exec homeassistant hass --script auth -c /config list
docker compose exec homeassistant hass --script auth -c /config change_password USERNAME NEW_PASSWORD
task restart -- homeassistant
```

## The bulb does not join

A bulb remembers the network it was paired to. After `task prune` the Zigbee network
is new, so the bulb ignores it until it is factory-reset.

1. Click **Permit join** in Zigbee2MQTT (it closes by itself after about 4 minutes).
2. Keep the bulb close to the dongle and switch it off and on 5 times in a row.
3. Wait for the color sequence followed by solid warm white. No sequence means the
   reset did not register: repeat with a steadier rhythm.

`task logs -- zigbee2mqtt` shows `Device '0x...' joined` when it works.

## A device pairs but shows as "unsupported"

Zigbee2MQTT does not know that model yet. Update with `task pull`, then `task up`.
