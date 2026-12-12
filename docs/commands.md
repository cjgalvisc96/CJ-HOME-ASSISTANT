# Commands

Run `task` to list them.

| Command                        | What it does                                              |
| ------------------------------ | --------------------------------------------------------- |
| `task up`                      | Start everything and follow the logs; finds the dongle    |
| `task pair`                    | Open the Zigbee network and wait for a device to join     |
| `task verify`                  | Check that everything is set up and working               |
| `task check`                   | Validate the Home Assistant YAML                          |
| `task apply`                   | Validate, then restart Home Assistant and Zigbee2MQTT     |
| `task backup`                  | Archive config and data into `BACKUP_DIR`                 |
| `task down`                    | Stop and remove the containers, keep the data             |
| `task ps`                      | Container status                                          |
| `task logs`                    | Follow all logs; one service: `task logs -- zigbee2mqtt`  |
| `task restart -- zigbee2mqtt`  | Restart one service (or all, without arguments)           |
| `task dongle`                  | Show which dongle `task up` will use                      |
| `task mqtt:watch`              | Print every MQTT message live                             |
| `task shell`                   | Shell inside the Home Assistant container                 |
| `task pull`                    | Download the images for the versions in `.env`            |
| `task prune`                   | Delete all runtime state and start from scratch           |
| `task docs:serve`              | Preview this documentation at http://localhost:8000       |

Ctrl+C in `task up` or `task logs` only stops the log view. The containers keep
running.

## Settings in `.env`

Every machine-level setting is in `.env`; nothing needs editing in
`docker-compose.yaml` or in Zigbee2MQTT's own configuration file. After changing a
value, run `task up`.

| Group          | Setting                                         | What it controls                                     |
| -------------- | ----------------------------------------------- | ---------------------------------------------------- |
| General        | `TZ`                                            | Time zone of the containers and of Home Assistant    |
| General        | `PUID`, `PGID`                                  | Owner of Zigbee2MQTT's files                         |
| General        | `BACKUP_DIR`                                    | Where `task backup` writes                           |
| Home Assistant | `HA_VERSION`                                    | Image version                                        |
| Home Assistant | `HA_NAME`, `HA_USERNAME`, `HA_PASSWORD`         | Account created on a brand-new setup                 |
| Home Assistant | `HA_LANGUAGE`, `HA_COUNTRY`, `HA_LATITUDE`, `HA_LONGITUDE` | Language and home location, set with the account |
| Zigbee2MQTT    | `Z2M_VERSION`                                   | Image version                                        |
| Zigbee2MQTT    | `ZIGBEE_ADAPTER`, `ZIGBEE_CHANNEL`              | Dongle type and radio channel                        |
| Zigbee2MQTT    | `ZIGBEE_DONGLE`                                 | Optional: force a dongle path instead of auto-detect |
| Mosquitto      | `MOSQUITTO_VERSION`                             | Image version                                        |

The account and location values are only used when the account is created; later
changes are made in the Home Assistant UI. When this repo adds a setting,
`task init` appends it to your `.env` and leaves your values alone.

## Data, backups and starting over

| Path                     | Content                                         |
| ------------------------ | ----------------------------------------------- |
| `homeassistant/config/`  | Home Assistant config, account and database     |
| `zigbee2mqtt/data/`      | Zigbee2MQTT config, network key, paired devices |
| `mosquitto-data` volume  | Broker persistence                              |

Only the YAML you write in those folders is committed; the rest is runtime state.

`task backup` writes a dated archive of both folders into `BACKUP_DIR`. The history
database is left out: copying it while Home Assistant runs can corrupt the copy.
The archive contains your login data and the Zigbee network key, so keep it private.

`task prune` asks for confirmation, then deletes the containers, the broker volume
and every git-ignored file in both folders: your account, the Zigbee network and the
pairings. The tracked YAML, `.env`, backups and images are kept. Devices must be
paired again, and get their names back from `devices.yaml`.
