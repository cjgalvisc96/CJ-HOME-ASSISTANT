# Setup from scratch

From an empty machine to a bulb you can control. One command does the automatic
part; four short steps in the browser and at the lamp cannot be automated.

| #   | Step                                  | Who                       |
| --- | ------------------------------------- | ------------------------- |
| 0   | Install Docker and Task, clone        | You, once per machine     |
| 1   | `task up`                             | Automatic                 |
| 2   | Create the Home Assistant account     | You, in the browser       |
| 3   | Disable Bluetooth, add MQTT           | You, in the browser       |
| 4   | Pair the bulb                         | You, at the lamp          |
| 5   | Put the bulb in its room group        | You, optional             |
| 6   | Check that everything works           | Automatic                 |

After `task prune` you are back at step 1, and steps 2 to 5 have to be done again.

## 0. Prerequisites (manual, once)

Install [Docker](https://docs.docker.com/engine/install/) and
[Task](https://taskfile.dev/installation/), then:

```bash
git clone https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT.git
cd CJ-HOME-ASSISTANT
```

## 1. Start everything (automatic)

Plug the dongle in and run:

```bash
task up
```

That one command:

- creates `.env`, the Zigbee2MQTT configuration and the files Home Assistant saves
  UI-made automations in (nothing is overwritten if it already exists);
- finds the dongle under `/dev/serial/by-id/`;
- downloads the three images and starts Mosquitto, Zigbee2MQTT and Home Assistant;
- lets Zigbee2MQTT create a new Zigbee network with a random key;
- loads the rooms, scenes and automations declared in
  `homeassistant/config/packages/`.

Wait for `Zigbee2MQTT started!` in the logs, then press Ctrl+C. The containers keep
running.

Without a dongle, `task up` starts only Home Assistant and Mosquitto. Plug it in and
run `task up` again to add Zigbee2MQTT.

## 2. Create the Home Assistant account (manual)

Open http://localhost:8123 and follow the welcome screens: name, username, password,
home location. Home Assistant has no supported way to script this.

## 3. Disable Bluetooth and add MQTT (manual)

Both are in Settings > Devices & services.

**Disable Bluetooth.** Home Assistant sets up the PC's Bluetooth adapter by itself,
but this lab gives it no Bluetooth access, so it only fills the logs with errors.
Open **Bluetooth**, then the three-dot menu > **Disable**.

**Add MQTT.** Click **Add integration**, choose **MQTT**, and enter:

| Field    | Value       |
| -------- | ----------- |
| Broker   | `localhost` |
| Port     | `1883`      |
| User     | empty       |
| Password | empty       |

A **Zigbee2MQTT Bridge** device appears a few seconds later. The broker address
cannot be set from YAML, which is why this step is manual.

## 4. Pair the bulb (manual)

1. Open http://localhost:8080 and click **Permit join**. It stays open about
   4 minutes.
2. Factory-reset the bulb, close to the dongle: with it powered, switch it off and
   on 5 times in a row. It flashes warm white, cold white, red, green and blue, then
   stays solid warm white. That is pairing mode, and it lasts 3 minutes.
3. The bulb appears in Zigbee2MQTT within a few seconds.

What happens by itself after that:

- A device already listed in `zigbee2mqtt/data/devices.yaml` gets its name from
  there. A new one gets its address as name: rename it room-first (for example
  `kitchen_light_1`) and commit the change to `devices.yaml`.
- The bulb shows up in Home Assistant as `light.living_room_bulb`.
- The "Living room relax" scene and the sunset automation start working, because
  they refer to that entity.

## 5. Put the bulb in its room group (manual, optional)

Groups are declared in `zigbee2mqtt/data/groups.yaml`, but membership is stored on
the bulb, so it has to be added once while it is powered. In the Zigbee2MQTT UI open
**Groups** and add `living_room_bulb` to `living_room_lights`, or run:

```bash
docker compose exec mosquitto mosquitto_pub \
  -t zigbee2mqtt/bridge/request/group/members/add \
  -m '{"group":"living_room_lights","device":"living_room_bulb"}'
```

With one bulb a group changes nothing. It matters once a room has several lights.

## 6. Check (automatic)

```bash
task ps       # three containers, all "Up"
task check    # the Home Assistant YAML is valid
```

Then toggle the bulb from Home Assistant. In Settings > Automations & scenes you
should see "Living room relax at sunset" and the "Living room relax" scene.

## From here on

Edit the YAML and run `task apply`. See [Configuration as code](declarative.md) for
how devices, rooms and automations are organised.

- `task mqtt:watch`, then toggle the bulb: you see the raw JSON going through MQTT.
- Change the brightness in the "Living room relax" scene and `task apply`.
- Add the bulb to a dashboard and play with color and brightness.
