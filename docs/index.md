# CJ Home Assistant Lab

A small home lab to learn Home Assistant: one Zigbee bulb, one USB dongle, three
Docker containers.

![The lab: bulb, dongle box, Zigbee2MQTT and Home Assistant on screen](images/lab.jpg){ width="420" }

## How it works

```mermaid
flowchart LR
    bulb([Zigbee bulb]) <-. radio .-> dongle[Sonoff dongle]
    dongle <-- USB --> z2m[Zigbee2MQTT]
    z2m <-- MQTT --> mq[(Mosquitto)]
    mq <-- MQTT --> ha[Home Assistant]
```

| Service        | What it does                                   | URL                   |
| -------------- | ---------------------------------------------- | --------------------- |
| Home Assistant | Dashboards, automations, the "brain"           | http://localhost:8123 |
| Zigbee2MQTT    | Talks Zigbee through the dongle, pairs devices | http://localhost:8080 |
| Mosquitto      | MQTT broker, the message bus between the two   | `localhost:1883`      |

Zigbee2MQTT and Home Assistant never talk to each other directly. Both only speak
MQTT, and Mosquitto passes the messages along. That keeps them independent: you can
restart Home Assistant without taking the Zigbee network down.

## Hardware

| Part        | Model                                                   |
| ----------- | ------------------------------------------------------- |
| Coordinator | Sonoff Dongle Plus MG24 (EFR32MG24, EmberZNet 7.4.5)    |
| Light       | Third Reality Smart Color Bulb ZL4 (`3RCB02070Z`)       |
| Host        | Ubuntu 24.04 with Docker                                |

## Next

- [Setup](setup.md): every step from scratch, automatic and manual.
- [Configuration as code](declarative.md): rooms, devices and automations in YAML.
- [Tour](tour.md): screenshots of what you should see.
- [Commands](commands.md): the `task` shortcuts.
- [Troubleshooting](troubleshooting.md): problems hit while building this.
