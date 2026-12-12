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

## Quick start

You need Docker and [Task](https://taskfile.dev).

```bash
task up       # plug the dongle in first: it is found automatically
```

Then create your account at http://localhost:8123, add the **MQTT** integration
(broker `localhost`, port `1883`) and pair the bulb from http://localhost:8080.
The full walkthrough is in [Setup](docs/setup.md).

## Documentation

- [Setup](docs/setup.md): from zero to a bulb you can control
- [Configuration as code](docs/declarative.md): rooms, devices and automations in YAML
- [Tour](docs/tour.md): screenshots of the running lab
- [Commands](docs/commands.md): every `task` shortcut and where the data lives
- [Troubleshooting](docs/troubleshooting.md): problems hit while building this

Preview it as a site with `task docs:serve` (http://localhost:8000).
