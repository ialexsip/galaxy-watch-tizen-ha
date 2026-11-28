# Reviving Samsung Galaxy Watch (Tizen) with Home Assistant – Local Monitoring, No Root, No Cloud

Hello everyone! I wanted to give a legacy Samsung Galaxy Watch a second life by exposing its battery and system telemetry directly to Home Assistant. After experimenting with the native Tizen environment, I ended up with a small HTTP server and an event-driven controller. No wearable application, root access or permanent SDB connection is required for this implementation on the tested device.

This is an unofficial experimental project, not a Samsung-supported integration. The watch-side files below are the working source exported from the device. The generic Home Assistant configuration and fresh-install instructions are prepared for this release and have not been independently tested on a clean installation.

## Compatibility and features

Tested device reported during development: Samsung Galaxy Watch 42 mm (SM-R810), Tizen 5.5.0.2. The server hardcodes this model; it does not detect the model automatically. Other models and firmware versions are untested. The implementation depends on firmware-specific paths, user ID, Node.js and user systemd availability.

- Battery percentage, charging status, battery temperature and uptime.
- Local HTTP JSON API, port 8765; no cloud required for telemetry.
- Wi-Fi and brightness events, persistent enable/disable preference.
- High → Low → High starts monitoring; Low → High → Low stops it.
- Controller starts via a user systemd service; automatic startup depends on the firmware starting the user manager.
- One REST request every five minutes in the example configuration.

See [manual installation](docs/installation.md), [architecture](docs/architecture.md), [troubleshooting](docs/troubleshooting.md), [security](docs/security.md) and [manual removal](docs/uninstallation.md). The Home Assistant examples are in `home-assistant/`. No automated installer is included.

## License

This project is released under the [MIT License](LICENSE).
