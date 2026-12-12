# CJ-HOME-ASSISTANT

[![CI](https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT/actions/workflows/ci.yaml/badge.svg)](https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT/actions/workflows/ci.yaml)

A home lab to learn Home Assistant with Docker: one Zigbee bulb, one USB dongle,
three containers.

<img src="docs/images/lab.jpg" alt="The lab: bulb, dongle box, Zigbee2MQTT and Home Assistant on screen" width="360">

```
Zigbee bulb ~~radio~~> Sonoff dongle --USB--> Zigbee2MQTT --MQTT--> Mosquitto <--MQTT--> Home Assistant
```

## Setup from scratch

You need [Docker](https://docs.docker.com/engine/install/) and
[Task](https://taskfile.dev/installation/).

| #   | Step                                                 | Who       |
| --- | ---------------------------------------------------- | --------- |
| 1   | `task init`, then set `HA_PASSWORD` in `.env`        | Manual    |
| 2   | Plug the dongle in and run `task up`                 | Automatic |
| 3   | `task pair`, then switch the bulb off and on 5 times | Manual    |
| 4   | `task verify`                                        | Automatic |

Home Assistant is at http://localhost:8123 and Zigbee2MQTT at http://localhost:8080.

## Documentation

- [Overview](docs/index.md): how the pieces fit, and the hardware
- [Setup](docs/setup.md): the four steps in detail
- [Configuration as code](docs/declarative.md): rooms, devices and automations in YAML
- [Commands](docs/commands.md): every `task` shortcut and the settings in `.env`
- [Tour](docs/tour.md): screenshots of the running lab
- [Troubleshooting](docs/troubleshooting.md)

`task docs:serve` previews the docs as a site at http://localhost:8000.
