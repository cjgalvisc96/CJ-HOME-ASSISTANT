# Seed files

`core.config_entries.json` is copied by `task init` to
`homeassistant/config/.storage/core.config_entries` when that file does not exist
yet, so a brand-new Home Assistant starts already connected to the MQTT broker
(`localhost:1883`). Home Assistant cannot read the broker address from YAML.

It is only used on a fresh setup. An existing install is never touched.

The format is internal to Home Assistant and was taken from version 2026.12.2.
After an upgrade, add the MQTT integration by hand once on a scratch setup and
compare the entry it writes with this file.
