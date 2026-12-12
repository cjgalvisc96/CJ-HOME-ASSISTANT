# CJ-HOME-ASSISTANT

[![CI](https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT/actions/workflows/ci.yaml/badge.svg)](https://github.com/cjgalvisc96/CJ-HOME-ASSISTANT/actions/workflows/ci.yaml)

A home lab to learn Home Assistant with Docker: one Zigbee bulb, one USB dongle,
three containers.

<img src="docs/images/lab.jpg" alt="The lab: bulb, dongle box, Zigbee2MQTT and Home Assistant on screen" width="360">

```
Zigbee bulb ~~radio~~> Sonoff dongle --USB--> Zigbee2MQTT --MQTT--> Mosquitto <--MQTT--> Home Assistant
```

| Service        | What it does                                   | URL                   |
| -------------- | ---------------------------------------------- | --------------------- |
| Home Assistant | Dashboards, automations, the "brain"           | http://localhost:8123 |
| Zigbee2MQTT    | Talks Zigbee through the dongle, pairs devices | http://localhost:8080 |
| Mosquitto      | MQTT broker, the message bus between the two   | `localhost:1883`      |

**Hardware:** Sonoff Dongle Plus MG24 and a Third Reality Smart Color Bulb ZL4.

## Setup from scratch

You need [Docker](https://docs.docker.com/engine/install/) and
[Task](https://taskfile.dev/installation/).

| #   | Step                                                              | Who       |
| --- | ----------------------------------------------------------------- | --------- |
| 1   | `task init`, then set `HA_PASSWORD` in `.env`                     | Manual    |
| 2   | Plug the dongle in and run `task up`                              | Automatic |
| 3   | `task pair`, then switch the bulb off and on 5 times              | Manual    |
| 4   | `task check`                                                      | Automatic |

`task up` finds the dongle, starts the three containers, creates your Home Assistant
account from `.env`, connects it to the broker and loads the rooms, scenes and
automations declared in YAML. The paired bulb gets its name from
`zigbee2mqtt/data/devices.yaml` and appears in Home Assistant by itself. Each step
is explained in [Setup](docs/setup.md).

## Documentation

- [Setup](docs/setup.md): every step from scratch, automatic and manual
- [Configuration as code](docs/declarative.md): rooms, devices and automations in YAML
- [Tour](docs/tour.md): screenshots of the running lab
- [Commands](docs/commands.md): every `task` shortcut and where the data lives
- [Troubleshooting](docs/troubleshooting.md): problems hit while building this

Preview it as a site with `task docs:serve` (http://localhost:8000).
