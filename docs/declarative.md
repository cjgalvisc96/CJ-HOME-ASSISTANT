# Configuration as code

Devices, groups, scenes and automations are declared in YAML files tracked in git.
Adding a device or a room means editing YAML and running `task apply`.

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
  blueprints/automation/cj/    # tracked: reusable logic
    motion_light.yaml
  automations.yaml             # ignored: created in the UI
  scripts.yaml                 # ignored: created in the UI
  scenes.yaml                  # ignored: created in the UI
  (everything else)            # ignored: runtime files, .storage, secrets
```

The file count grows with rooms, not with devices: 50 devices in 8 rooms is still
about a dozen files.

## Conventions

1. Organise by room, never by type.
2. Names start with the room: `kitchen_light_1`, `hall_motion_1`. Automation ids
   follow the same idea: `kitchen_motion_on`.
3. A new room is a new file in `packages/`. A new device is one entry in
   `devices.yaml` plus lines in its room file.
4. Split a room file into a folder (`packages/kitchen/kitchen_lights.yaml`) only
   when it passes about 300 lines. File names must stay unique across `packages/`,
   subfolders included.
5. When the same automation appears in a third room, make it a blueprint.
6. Every YAML automation has an `id`, so traces work in the UI.

## Daily workflow

```bash
# 1. edit the YAML
task apply      # 2. validate, then restart Home Assistant and Zigbee2MQTT
git commit      # 3. keep it
```

`task apply` stops before restarting if the Home Assistant configuration has errors.
`task check` runs only the validation.

## Add a device

1. Pair it with `task pair` (see [Setup](setup.md#3-pair-the-bulb-manual)).
   Zigbee2MQTT adds it to `zigbee2mqtt/data/devices.yaml` under its address.
2. Give it a room-first name, in the Zigbee2MQTT UI or by editing the file:

    ```yaml
    '0xc4d7fdbb25410000':
      friendly_name: living_room_bulb
    ```

3. Use it in the room file. The entity id comes from the friendly name:
   `living_room_bulb` is `light.living_room_bulb` in Home Assistant.
4. `task apply`, then commit.

You can also list a device in `devices.yaml` before pairing it: it gets its name the
moment it joins.

Zigbee2MQTT rewrites `devices.yaml` and `groups.yaml` whenever something changes, for
example a rename in its UI. Comments in those two files are lost, so keep notes here
in the docs. After pairing or renaming, `git diff` shows the change to commit.

**Public repository:** `devices.yaml` contains the Zigbee address of each device. It
is a hardware identifier, not a secret, but it is visible to anyone who can read the
repo.

## Add a room

1. Create `homeassistant/config/packages/<room>.yaml`. Use `living_room.yaml` as the
   model: scenes and automations for that room only.
2. Add a group for its lights in `zigbee2mqtt/data/groups.yaml`:

    ```yaml
    '2':
      friendly_name: kitchen_lights
    ```

3. `task apply`, then put devices in the group from the Zigbee2MQTT UI (Groups), or:

    ```bash
    docker compose exec mosquitto mosquitto_pub \
      -t zigbee2mqtt/bridge/request/group/members/add \
      -m '{"group":"kitchen_lights","device":"kitchen_light_1"}'
    ```

Group members are stored on the devices themselves, not in the YAML, and a device
must be powered to be added. A group switches all its lights in one Zigbee command,
so they change together.

## Blueprints

`blueprints/automation/cj/motion_light.yaml` turns a light on with motion and off
after a wait. Each room that needs it adds a few lines:

```yaml
automation:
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
- Automations, scripts and scenes you build in the UI keep working. They are saved
  in `automations.yaml`, `scripts.yaml` and `scenes.yaml`, which are not tracked.
  Move one into a room file when you want it in git.

## Upgrades

Image versions are pinned in `.env`. To upgrade, read the release notes, change the
number, then run `task backup` and `task up`. Afterwards check the three
items under [What is not in YAML](#what-is-not-in-yaml).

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

## Migrating an existing install

`task init` never overwrites `zigbee2mqtt/data/configuration.yaml`, so an install
made before this structure needs two manual edits:

1. In `zigbee2mqtt/data/configuration.yaml`, replace the `devices:` block with these
   lines, and move the entries it held into `zigbee2mqtt/data/devices.yaml`:

    ```yaml
    devices: devices.yaml
    groups: groups.yaml
    availability:
      enabled: true
    ```

2. Home Assistant created `homeassistant/config/` as root, which blocks git from
   writing the tracked files there. Hand the folder back to your user once:

    ```bash
    docker compose run --rm --no-deps --entrypoint sh homeassistant \
      -c "chown -R $(id -u):$(id -g) /config"
    ```
