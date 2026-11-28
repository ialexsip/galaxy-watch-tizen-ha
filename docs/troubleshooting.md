## Verification and troubleshooting

Reconnect via SDB as above, enter the watch shell, and export the user bus variables before running systemctl commands.

```sh
export XDG_RUNTIME_DIR=/run/user/5001
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/5001/bus
systemctl --user status ha-watch-control.service
systemctl --user status ha-watch.service
cat /home/owner/share/ha-monitor-enabled
 tail -n 30 /home/owner/share/ha-control.log
cat /sys/class/net/wlan0/carrier
/sbin/ip -4 addr show dev wlan0
```

- Unauthorized SDB: approve the prompt on the watch; check debugging and Wi-Fi. If no prompt appears, disconnect/reconnect and consult Samsung's debugging guide.
- HTTP unreachable: confirm Wi-Fi carrier, IPv4 address, preference and unit status. In Auto mode, Bluetooth connectivity does not guarantee Wi-Fi connectivity.
- Gesture not recognized: confirm raw brightness values and the 15-second window; wait for the 20-second cooldown. Use `/usr/bin/udevadm monitor --kernel --property --subsystem-match=backlight` to observe events (Ctrl+C to stop).
- Unit bus error: check the exported environment variables and socket. Do not assume other firmware uses the same UID.
- Reboot test: reboot normally using the watch UI, reconnect when Wi-Fi returns and check the controller and preference. Repeat with monitoring disabled and enabled. Confirm API availability after Wi-Fi disconnect/reconnect.
- The controller logs to a file with no automatic rotation. Monitor size and remove old logs manually when appropriate. Logs contain local timestamps; sanitize them before sharing.

After installation, test the API with SDB disconnected. Disabling debugging is desirable if monitoring and user services still work after doing so; this behavior must be checked on the specific firmware.

## Battery impact and limitations

No controlled battery-drain measurements are included. The architecture avoids periodic telemetry reads on the watch, but the background processes, 60-second listener checks, Wi-Fi and HTTP requests may still affect battery life. The configured five-minute interval is a starting point, not a measured optimum. The listener health check is not a guarantee that every event is received. Automatic startup depends on the firmware's user systemd manager. The controller and API were recovered from a working device; a clean-install and cross-model test are still needed.
