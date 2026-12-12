# Setup

You need Docker, [Task](https://taskfile.dev) and the dongle. Everything runs from
the repository root.

## 1. Start everything

Plug the dongle in and run:

```bash
task up
```

`task up` finds the dongle under `/dev/serial/by-id/` by itself. Wait for
`Zigbee2MQTT started!` in the logs, then press Ctrl+C (the containers keep running).

Without a dongle, `task up` starts only Home Assistant and Mosquitto. Plug it in and
run `task up` again to add Zigbee2MQTT.

## 2. Set up Home Assistant

Open http://localhost:8123 and create your account. Then:

**Disable Bluetooth.** Home Assistant discovers the PC's Bluetooth adapter by itself.
This lab gives it no Bluetooth access, so disable that integration to keep the logs
clean: Settings > Devices & services > Bluetooth > three-dot menu > **Disable**.

**Add MQTT.** Settings > Devices & services > Add integration > **MQTT**:

| Field    | Value       |
| -------- | ----------- |
| Broker   | `localhost` |
| Port     | `1883`      |
| User     | empty       |
| Password | empty       |

A **Zigbee2MQTT Bridge** device appears a few seconds later.

## 3. Pair the bulb

1. Open http://localhost:8080 and click **Permit join**.
2. Factory-reset the bulb: with it powered, switch it off and on 5 times in a row.
   It flashes warm white, cold white, red, green and blue, then stays solid warm
   white. That is pairing mode, and it lasts 3 minutes.
3. The bulb appears in Zigbee2MQTT. A device already listed in
   `zigbee2mqtt/data/devices.yaml` gets its name by itself; otherwise rename it
   (for example `living_room_bulb`).
4. It shows up in Home Assistant under the MQTT integration as a light.

## 4. Make it yours

The scene and automation that ship with this repo are in
`homeassistant/config/packages/living_room.yaml`. Edit the YAML, then:

```bash
task apply
```

See [Configuration as code](declarative.md) for how devices, rooms and automations
are organised.

## Things to try next

- `task mqtt:watch`, then toggle the bulb: you see the raw JSON going through MQTT.
- Change the brightness in the "Living room relax" scene and `task apply`.
- Add the bulb to a dashboard and play with color and brightness.
