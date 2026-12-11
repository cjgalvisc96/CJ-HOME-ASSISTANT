# Tour

What the lab looks like once the bulb is paired.

## Zigbee2MQTT

### Devices

Every paired device, its model and its signal quality (LQI).

![Zigbee2MQTT device list](images/z2m-devices.png)

### Dashboard

Quick controls for each device, without going through Home Assistant.

![Zigbee2MQTT dashboard](images/z2m-dashboard.png)

### Device details

"Native support" means Zigbee2MQTT knows this exact model.

![Zigbee2MQTT device details](images/z2m-device-info.png)

### Exposes

Everything the bulb can do: state, brightness, color temperature and color. Home
Assistant gets the same list through MQTT discovery.

![Zigbee2MQTT device exposes](images/z2m-device-exposes.png)

## Home Assistant

### MQTT integration

Both devices arrive through the broker at `localhost`: the bulb and the Zigbee2MQTT
bridge itself. Nothing was added by hand, MQTT discovery did it.

![Home Assistant MQTT integration](images/ha-mqtt.png)

### The bulb as a device

Controls, configuration and the activity log of every on/off.

![Home Assistant device page for the bulb](images/ha-device.png)

### Light control

Brightness, color wheel, color temperature and effects.

![Home Assistant light dialog](images/ha-light.png){ width="380" }

## The real thing

The bulb, controlled from Zigbee2MQTT (left) and Home Assistant (right).

![The lab](images/lab.jpg){ width="480" }
