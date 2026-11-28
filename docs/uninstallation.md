## Manual uninstallation

Connect using SDB, enter the watch shell and run the following. These commands delete only the named project files; if you had earlier files with the same names, restore your backups instead. Stop the controller first so it cannot restart the HTTP service.

```sh
export XDG_RUNTIME_DIR=/run/user/5001
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/5001/bus
systemctl --user stop ha-watch-control.service
systemctl --user disable ha-watch-control.service
systemctl --user stop ha-watch.service
systemctl --user disable ha-watch.service
rm -f /home/owner/.config/systemd/user/ha-watch-control.service /home/owner/.config/systemd/user/ha-watch.service
rm -f /home/owner/share/watch-server.js /home/owner/share/ha-watch-control.sh
rm -f /home/owner/share/ha-monitor-enabled /home/owner/share/ha-control.log
systemctl --user daemon-reload
```

Remove the corresponding REST configuration and dashboard card from Home Assistant, check configuration and restart. Disable debugging on the watch if no longer required and restore your preferred Wi-Fi mode.
