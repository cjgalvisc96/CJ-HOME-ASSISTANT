# Setup from scratch

Four steps, from an empty machine to a bulb you can control. You need
[Docker](https://docs.docker.com/engine/install/),
[Task](https://taskfile.dev/installation/) and a clone of this repository.

After `task prune` you start again at step 2.

## 1. Put your password in `.env` (manual)

```bash
task init
```

This creates `.env`. Open it and set the account Home Assistant should be created
with; the other settings have working defaults (see [Commands](commands.md#settings-in-env)).

```bash
HA_USERNAME=admin
HA_PASSWORD=choose-a-password
HA_LATITUDE=40.4      # optional, for sunrise and sunset
HA_LONGITUDE=-3.7
```

`.env` is never committed, and the password is read only once: you can delete it
afterwards. To create the account in the browser instead, leave `HA_PASSWORD` empty.

## 2. Start everything (automatic)

Plug the dongle in and run:

```bash
task up
```

It finds the dongle, starts the three containers, creates a new Zigbee network,
creates your Home Assistant account, connects Home Assistant to the MQTT broker and
loads the rooms, scenes and automations declared in YAML.

Wait for `Zigbee2MQTT started!` in the logs, then press Ctrl+C; the containers keep
running. Log in at http://localhost:8123.

Without a dongle, only Home Assistant and Mosquitto start. Plug it in and run
`task up` again.

## 3. Pair the bulb (manual)

```bash
task pair
```

It opens the Zigbee network for 4 minutes and waits. Put the bulb in pairing mode,
close to the dongle: with it powered, switch it off and on 5 times in a row. It
flashes warm white, cold white, red, green and blue, then stays solid warm white.
A brand-new device is already in pairing mode the first time it is powered.

This is the one step no software can do: Zigbee requires someone at the device, so
that nobody nearby can take it over by radio.

Once it has joined, the bulb takes its name from `zigbee2mqtt/data/devices.yaml`
and appears in Home Assistant as `light.living_room_bulb`. A device that is not in
that file gets its address as name: see
[Add a device](declarative.md#add-a-device).

## 4. Verify (automatic)

```bash
task verify
```

It checks the containers, the broker, your account, the MQTT connection, the YAML,
the dongle and every paired device, one line per check:

```
Zigbee
  ok    Zigbee2MQTT is connected to the dongle and the broker
  ok    living_room_bulb is paired and online

Result: everything works.
```

A `FAIL` line says what to do about it. A `WARN` is worth a look but not broken, for
example a bulb that is switched off.

## From here on

Edit the YAML and run `task apply`: see [Configuration as code](declarative.md).
To watch what the bulb says, run `task mqtt:watch` and toggle it.
