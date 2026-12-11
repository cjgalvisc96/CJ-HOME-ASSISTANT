# Commands

Run `task` to list them.

| Command                        | What it does                                              |
| ------------------------------ | --------------------------------------------------------- |
| `task up`                      | Start everything and follow the logs (dongle plugged in)  |
| `task up:core`                 | Start only Home Assistant and Mosquitto                   |
| `task down`                    | Stop and remove the containers, keep the data             |
| `task ps`                      | Container status                                          |
| `task logs`                    | Follow all logs; one service: `task logs -- zigbee2mqtt`  |
| `task restart -- zigbee2mqtt`  | Restart one service (or all, without arguments)           |
| `task dongle`                  | Show the dongle path for `.env`                           |
| `task mqtt:watch`              | Print every MQTT message live                             |
| `task shell`                   | Shell inside the Home Assistant container                 |
| `task pull`                    | Download newer images, then `task up` to apply            |
| `task prune`                   | Delete everything and start from scratch                  |
| `task docs:serve`              | Preview this documentation at http://localhost:8000       |
| `task docs:build`              | Build the documentation into `site/`                      |

Ctrl+C in `task up` or `task logs` only stops the log view. The containers keep
running.

## Where the data lives

| Path                     | Content                                         |
| ------------------------ | ----------------------------------------------- |
| `homeassistant/config/`  | Home Assistant config and database (root-owned) |
| `zigbee2mqtt/data/`      | Zigbee2MQTT config, network key, paired devices |
| `mosquitto-data` volume  | Broker persistence                              |
| `.env`                   | Dongle path, timezone, user id                  |

None of these are committed. Back up the first two folders: they are your whole
setup.

## Starting over

`task prune` asks for confirmation, then deletes the containers, both data folders
and the broker volume. `.env` and the downloaded images are kept, so `task up` gives
you a brand-new setup. Paired devices must be factory-reset and paired again.
