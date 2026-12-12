# Configuration as code

Devices, rooms, scenes, scripts, automations and dashboards are declared in YAML
files tracked in git. Adding one means editing a file and running `task apply`.
This page has one recipe per kind of thing.

## Structure

```
zigbee2mqtt/
  configuration.example.yaml   # template, copied by `task init`
  data/
    devices.yaml               # tracked: all devices
    groups.yaml                # tracked: one group per room
    configuration.yaml         # ignored: holds the network key

homeassistant/config/
  configuration.yaml           # tracked
  packages/                    # tracked: one file per room
    living_room.yaml
    house.yaml                 # logic that spans rooms
  dashboards/                  # tracked: dashboards
    lab.yaml
  blueprints/automation/cj/    # tracked: reusable logic
    motion_light.yaml
  automations.yaml             # tracked: the bulb's daily routine, editable in the UI
  scripts.yaml                 # tracked: wake up, good night, blink
  scenes.yaml                  # tracked: light moods
  (everything else)            # ignored: runtime files, .storage, secrets
```

The file count grows with rooms, not with devices: 50 devices in 8 rooms is still
about a dozen files.

## Where each thing goes

| To add a...  | Edit                                                    | Then                    |
| ------------ | ------------------------------------------------------- | ----------------------- |
| Device       | `zigbee2mqtt/data/devices.yaml` (after `task pair`)     | `task apply`            |
| Group        | `zigbee2mqtt/data/groups.yaml`                          | `task apply`            |
| Room         | a new `packages/<room>.yaml`                            | `task apply`            |
| Scene        | `scenes.yaml`, or `scene:` in a room file               | `task apply`            |
| Script       | `scripts.yaml`, or `script:` in a room file             | `task apply`            |
| Automation   | `automations.yaml`, or `automation:` in a room file     | `task apply`            |
| Blueprint    | `blueprints/automation/cj/<name>.yaml`                  | `task apply`            |
| Card         | `dashboards/lab.yaml`                                   | reload the browser page |
| Dashboard    | a new `dashboards/<name>.yaml` + `configuration.yaml`   | `task apply`            |

Paths without a folder are under `homeassistant/config/`. `task apply` checks the
Home Assistant YAML first and restarts nothing if it has errors. Finish with
`task verify` and a commit.

Scenes, scripts and automations can live in two places, and both are tracked:

| Place                                              | Edit it in the UI? | Use it for                              |
| -------------------------------------------------- | ------------------ | --------------------------------------- |
| `automations.yaml`, `scripts.yaml`, `scenes.yaml`  | Yes                | Things you want to tweak from the UI    |
| A room file in `packages/`                         | No, read-only      | Stable logic that belongs to one room   |

Whatever you create in the Home Assistant UI is saved in the first three files. The
UI rewrites the whole file and drops its comments; `git diff` shows the change.

## Conventions

1. Names start with the room: `kitchen_light_1`, `hall_motion_1`,
   `kitchen_motion_on`.
2. Organise packages by room, never by type. Logic that spans rooms goes in
   `packages/house.yaml`.
3. Every scene and automation has an `id`. Without one it cannot be edited in the UI
   and automation traces are not kept.
4. An id or name can exist only once across all files.
5. When the same automation appears in a third room, make it a blueprint.

## Add a device

1. Run `task pair` and put the device in pairing mode (see
   [Setup](setup.md#3-pair-the-bulb-manual)). Zigbee2MQTT adds it to
   `zigbee2mqtt/data/devices.yaml` under its address.
2. Give it a room-first name, by editing the file or in the Zigbee2MQTT UI:

    ```yaml
    '0xc4d7fdbb25410000':
      friendly_name: living_room_bulb
    '0x00124b0029aabbcc':
      friendly_name: kitchen_light_1
    ```

3. `task apply`. The entity id in Home Assistant comes from the name:
   `kitchen_light_1` becomes `light.kitchen_light_1`. A sensor gets one entity per
   measurement, for example `binary_sensor.hall_motion_1_occupancy`.
4. Use the entity in scenes, automations and dashboard cards, as below.

The address is the device's factory identifier (its IEEE address) and never changes.
If it is printed on the device or its box, you can add the entry before pairing and
the device takes its name the moment it joins. That is also why devices get their
names back after `task prune`.

Zigbee2MQTT rewrites `devices.yaml` and `groups.yaml` when something changes, and
drops any comments in them.

## Add a group

A group switches several lights with one Zigbee command, so they change together.
Home Assistant shows it as one light, for example `light.kitchen_lights`.

1. Declare it in `zigbee2mqtt/data/groups.yaml` with the next free number:

    ```yaml
    '1':
      friendly_name: living_room_lights
    '2':
      friendly_name: kitchen_lights
    ```

2. `task apply`.
3. Add the members in the Zigbee2MQTT UI (Groups), or with:

    ```bash
    docker compose exec mosquitto mosquitto_pub \
      -t zigbee2mqtt/bridge/request/group/members/add \
      -m '{"group":"kitchen_lights","device":"kitchen_light_1"}'
    ```

Members are stored on the devices themselves, not in the YAML, so a device must be
powered to be added, and must be added again after it is re-paired.

## Add a room

1. Create `homeassistant/config/packages/kitchen.yaml`. The file name is free but
   must be unique; Home Assistant loads every file in the folder.

    ```yaml
    # Kitchen.
    scene:
      - id: kitchen_cooking
        name: Kitchen cooking
        entities:
          light.kitchen_lights:
            state: "on"
            brightness: 255
            color_temp_kelvin: 4500

    automation:
      - id: kitchen_off_at_midnight
        alias: Kitchen off at midnight
        triggers:
          - trigger: time
            at: "00:00:00"
        actions:
          - action: light.turn_off
            target:
              entity_id: light.kitchen_lights
    ```

2. Add a group for its lights (previous section) and a section on the dashboard
   (below).
3. `task apply`.

## Add a scene

A scene is a saved state: which lights are on, how bright, what color. Add an entry
to `scenes.yaml`:

```yaml
- id: living_room_reading
  name: Living room reading
  icon: mdi:book-open-variant
  entities:
    light.living_room_bulb:
      state: "on"
      brightness: 200          # 1 to 255
      color_temp_kelvin: 3500  # this bulb: 2200 (warm) to 7000 (cold)
```

For a color use `rgb_color: [255, 60, 0]` instead of `color_temp_kelvin`. The name
gives the entity id: `scene.living_room_reading`.

## Add a script

A script is a sequence of actions you start yourself, from a dashboard or from an
automation. Add an entry to `scripts.yaml`; the key is the entity id
(`script.good_night`):

```yaml
good_night:
  alias: Good night
  icon: mdi:bed
  mode: restart                # a second run replaces the first
  sequence:
    - action: scene.turn_on
      target:
        entity_id: scene.living_room_night_light
    - delay: "00:05:00"
    - action: light.turn_off
      target:
        entity_id: light.living_room_bulb
      data:
        transition: 10         # seconds to fade
```

## Add an automation

An automation runs by itself: **triggers** start it, optional **conditions** must
all be true, then the **actions** run. Add an entry to `automations.yaml`:

```yaml
- id: wind_down_in_the_evening
  alias: Wind down in the evening
  triggers:
    - trigger: time
      at: "22:30:00"
  conditions:
    - condition: state
      entity_id: light.living_room_bulb
      state: "on"
  actions:
    - action: scene.turn_on
      target:
        entity_id: scene.living_room_movie
      data:
        transition: 60
```

Common triggers:

| Trigger                                     | Starts when                          |
| ------------------------------------------- | ------------------------------------ |
| `trigger: time` with `at: "07:00:00"`       | The clock reaches that time          |
| `trigger: sun` with `event: sunset`         | Sunset or sunrise, with an `offset`  |
| `trigger: state` with `entity_id` and `to`  | An entity changes, e.g. motion to on |

To try one without waiting, open Settings > Automations & scenes, then the
automation's three-dot menu > **Run actions**. Its **Traces** show each past run
step by step.

## Add a blueprint

A blueprint is an automation with blanks, written once and used by several rooms.
`blueprints/automation/cj/motion_light.yaml` turns a light on with motion and off
after a wait. A room uses it with a few lines:

```yaml
- id: hall_motion_light
  alias: Hall motion light
  use_blueprint:
    path: cj/motion_light.yaml
    input:
      motion_entity: binary_sensor.hall_motion_1_occupancy
      light_target:
        entity_id: light.hall_light_1
      no_motion_wait: 120
```

To write a new one, copy `motion_light.yaml`: declare each blank under `input:` and
use it in the automation with `!input <name>`.

## Add a card or a dashboard

`dashboards/lab.yaml` is the "Lab" dashboard (http://localhost:8123/home-lab), with
one section per room. To add a card, put a tile under the room's `cards:` and
reload the browser page; no restart is needed.

```yaml
          # A light, with sliders
          - type: tile
            entity: light.kitchen_lights
            name: Kitchen
            features:
              - type: light-brightness
              - type: light-color-temp

          # A button that activates a scene
          - type: tile
            entity: scene.living_room_reading
            name: Reading
            tap_action:
              action: perform-action
              perform_action: scene.turn_on
              target:
                entity_id: scene.living_room_reading

          # A button that runs a script
          - type: tile
            entity: script.good_night
            name: Good night
            tap_action:
              action: perform-action
              perform_action: script.good_night
```

A new room is a new section in the same file:

```yaml
      - type: grid
        cards:
          - type: heading
            heading: Kitchen
            icon: mdi:silverware-fork-knife
          # tiles go here
```

A new dashboard is a new file in `dashboards/` plus an entry in
`configuration.yaml`, then `task apply`. The key is the URL and must contain a
hyphen:

```yaml
lovelace:
  dashboards:
    home-lab:
      mode: yaml
      title: Lab
      icon: mdi:flask
      filename: dashboards/lab.yaml
    home-energy:
      mode: yaml
      title: Energy
      icon: mdi:lightning-bolt
      filename: dashboards/energy.yaml
```

YAML dashboards are read-only in the UI. On a brand-new setup `task up` makes "Lab"
the one Home Assistant opens first; change that under Settings > Dashboards > **Set
as default**. Dashboards created in the UI keep working and are not tracked.

## What is not in YAML

- **The account and the MQTT connection.** Home Assistant does not read them from
  YAML, so `task up` sets them up on a brand-new install: the account through the
  same API the welcome screens use, from the values in `.env`, and the broker
  connection from `homeassistant/seed/`. Both rely on Home Assistant internals and
  were written for the pinned version, so test a fresh setup after an upgrade.
- **Bluetooth.** `configuration.yaml` lists the integrations of Home Assistant's
  default bundle one by one, without `bluetooth`. After an upgrade, compare the list
  with the bundle's current one (the command is in the file).
- **Pairing.** A person has to put the device in pairing mode; `task pair` does the
  rest.
- **Group members.** They are stored on the devices; see [Add a group](#add-a-group).

## Upgrades

Image versions are pinned in `.env`. To upgrade, read the release notes, change the
number, then run `task backup` and `task up`. Afterwards check the first
two items under [What is not in YAML](#what-is-not-in-yaml).

## Scaling to many devices

- Pair mains-powered devices first. They are the routers that extend the mesh, and
  battery devices then join through them.
- Pair each device in its final location, so it picks the right route from the start.
- Choose the Zigbee channel before pairing anything. It is `ZIGBEE_CHANNEL` in `.env`
  (11, 15, 20 or 25); changing it later can force some devices to be paired again.
- Keep smart bulbs powered. A bulb switched off at the wall is a missing router and
  shows as offline.
- Put the dongle on a short USB extension cable, away from USB 3 ports and the PC
  case, which interfere with Zigbee's radio band.
