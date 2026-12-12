# Commands

Run `task` to list them.

| Command                        | What it does                                              |
| ------------------------------ | --------------------------------------------------------- |
| `task up`                      | Start everything and follow the logs; finds the dongle    |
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
| `task pull`                    | Download newer images, then `task up` to apply            |
| `task prune`                   | Delete all runtime state and start from scratch           |
| `task docs:serve`              | Preview this documentation at http://localhost:8000       |
| `task docs:build`              | Build the documentation into `site/`                      |

Ctrl+C in `task up` or `task logs` only stops the log view. The containers keep
running.

## Where the data lives

| Path                     | Content                                         |
| ------------------------ | ----------------------------------------------- |
| `homeassistant/config/`  | Home Assistant config, account and database     |
| `zigbee2mqtt/data/`      | Zigbee2MQTT config, network key, paired devices |
| `mosquitto-data` volume  | Broker persistence                              |
| `.env`                   | Timezone, user id, backup folder                |

Only the YAML you write is committed (see [Configuration as code](declarative.md)).
The rest is runtime state and stays out of git.

## Backups

`task backup` writes a dated archive of both folders into `BACKUP_DIR` (set in
`.env`, `./backups` by default). The history database is left out: it only holds
graphs, and copying it while Home Assistant runs can corrupt the copy.

The archive contains your Home Assistant login data and the Zigbee network key.
Keep it private.

## Starting over

`task prune` asks for confirmation, then deletes the containers, the broker volume
and every git-ignored file in both data folders: your Home Assistant account, the
Zigbee network and the pairings. The tracked YAML, `.env`, backups and the downloaded
images are kept, so `task up` gives you a brand-new setup with your rooms and
automations already declared. Paired devices must be factory-reset and paired again;
they get their names back from `devices.yaml`.
