# Setup from scratch

From an empty machine to a bulb you can control, in four steps. The only things you
do by hand are choosing a password and switching the bulb off and on.

| #   | Step                                  | Who                    |
| --- | ------------------------------------- | ---------------------- |
| 1   | Put your password in `.env`           | You, once              |
| 2   | `task up`                             | Automatic              |
| 3   | `task pair`, then reset the bulb      | You, at the lamp       |
| 4   | `task verify`                         | Automatic              |

After `task prune` you start again at step 2, and the bulb has to be paired again.

## Before you start

Install [Docker](https://docs.docker.com/engine/install/) and
[Task](https://taskfile.dev/installation/), then:

```bash
git clone https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT.git
cd CJ-HOME-ASSISTANT
```

## 1. Put your password in `.env` (manual)

```bash
task init
```

This creates `.env` from the template. Open it and set the account Home Assistant
should be created with:

```bash
HA_NAME=Home
HA_USERNAME=admin
HA_PASSWORD=choose-a-password

# Optional: used for sunrise and sunset times.
HA_COUNTRY=ES
HA_LATITUDE=40.4
HA_LONGITUDE=-3.7
```

`.env` is never committed. The password is read once, when the account is created;
you can delete it from the file afterwards.

Prefer the browser? Leave `HA_PASSWORD` empty and create the account yourself at
http://localhost:8123 after step 2.

## 2. Start everything (automatic)

Plug the dongle in and run:

```bash
task up
```

That one command:

- creates the Zigbee2MQTT configuration and the files Home Assistant saves UI-made
  automations in (nothing is overwritten if it already exists);
- finds the dongle under `/dev/serial/by-id/`;
- downloads the three images and starts Mosquitto, Zigbee2MQTT and Home Assistant;
- lets Zigbee2MQTT create a new Zigbee network with a random key;
- connects Home Assistant to the MQTT broker, with no dialog to fill in;
- creates your Home Assistant account from `.env`, with time zone and location;
- loads the rooms, scenes and automations declared in
  `homeassistant/config/packages/`.

Wait for `Zigbee2MQTT started!` in the logs, then press Ctrl+C. The containers keep
running. Log in at http://localhost:8123.

Without a dongle, `task up` starts only Home Assistant and Mosquitto. Plug it in and
run `task up` again to add Zigbee2MQTT.

## 3. Pair the bulb (manual)

```bash
task pair
```

It opens the Zigbee network for 4 minutes and waits. Now put the bulb in pairing
mode, close to the dongle: with it powered, switch it off and on 5 times in a row.
It flashes warm white, cold white, red, green and blue, then stays solid warm white.
A brand-new device is already in pairing mode the first time it is powered.

`task pair` reports the device as soon as it has joined, then closes the network.
This is the one step no software can do: Zigbee requires someone at the device, so
that nobody nearby can take it over by radio.

What happens by itself after that:

- A device already listed in `zigbee2mqtt/data/devices.yaml` gets its name from
  there. A new one gets its address as name: rename it room-first (for example
  `kitchen_light_1`) and commit the change to `devices.yaml`.
- The bulb shows up in Home Assistant as `light.living_room_bulb`.
- The "Living room relax" scene and the sunset automation start working, because
  they refer to that entity.

Rooms with several lights also have a group; see
[Add a room](declarative.md#add-a-room) for putting a device in one.

## 4. Verify (automatic)

```bash
task verify
```

It checks the containers, the broker, your account, the MQTT connection, the YAML,
the dongle and every paired device, and prints one line per check:

```
Zigbee
  ok    Zigbee2MQTT is connected to the dongle and the broker
  ok    living_room_bulb is paired and online
  ok    Home Assistant sees Zigbee2MQTT

Result: everything works.
```

A `FAIL` line says what to do about it. A `WARN` is worth a look but not broken, for
example a bulb that is switched off.

Then toggle the bulb from Home Assistant. In Settings > Automations & scenes you
should see "Living room relax at sunset" and the "Living room relax" scene.

## From here on

Edit the YAML and run `task apply`. See [Configuration as code](declarative.md) for
how devices, rooms and automations are organised.

- `task mqtt:watch`, then toggle the bulb: you see the raw JSON going through MQTT.
- Change the brightness in the "Living room relax" scene and `task apply`.
- Add the bulb to a dashboard and play with color and brightness.
