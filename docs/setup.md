# Setup

You need Docker, [Task](https://taskfile.dev) and the dongle. Everything runs from
the repository root.

## 1. Start Home Assistant and the broker

```bash
task up:core
```

Open http://localhost:8123 and create your account.

Home Assistant discovers the PC's Bluetooth adapter by itself. This lab gives it no
Bluetooth access, so disable that integration to keep the logs clean:
Settings > Devices & services > Bluetooth > three-dot menu > **Disable**.

## 2. Tell Docker where the dongle is

Plug the dongle in and run:

```bash
task dongle
```

Copy the full `/dev/serial/by-id/...` path into `.env` as `ZIGBEE_DONGLE`. The path
contains the dongle's serial number, so it stays the same on any USB port. You only
do this once.

## 3. Start everything

```bash
task up
```

Wait for `Zigbee2MQTT started!` in the logs, then press Ctrl+C (the containers keep
running). Open http://localhost:8080.

## 4. Connect Home Assistant to MQTT

Settings > Devices & services > Add integration > **MQTT**:

| Field    | Value       |
| -------- | ----------- |
| Broker   | `localhost` |
| Port     | `1883`      |
| User     | empty       |
| Password | empty       |

A **Zigbee2MQTT Bridge** device appears a few seconds later.

## 5. Pair the bulb

1. In Zigbee2MQTT click **Permit join**.
2. Factory-reset the bulb: with it powered, switch it off and on 5 times in a row.
   It flashes warm white, cold white, red, green and blue, then stays solid warm
   white. That is pairing mode, and it lasts 3 minutes.
3. The bulb appears in Zigbee2MQTT. Rename it (for example `living_room_bulb`)
   before building automations on it.
4. It shows up in Home Assistant under the MQTT integration as a light.

## Things to try next

- `task mqtt:watch`, then toggle the bulb: you see the raw JSON going through MQTT.
- A first automation: turn the light on at sunset.
- Add the bulb to a dashboard and play with color and brightness.
