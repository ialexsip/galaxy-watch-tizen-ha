## Manual installation (Windows)

### 1. Downloads and requirements

- [Tizen Studio official download page (Samsung)](https://developer.samsung.com/smarttv/develop/tools/tizen-studio.html). Install the Windows SDK including its SDB tools; look in the installed `tools` directory for `sdb.exe`. A standalone SDB-only download is not verified. Keep the SDK's supporting files together; do not use Android ADB as a substitute.
- [SDB documentation](https://docs.stg.tizen.org/application/tizen-studio/common-tools/smart-development-bridge/).
- [Samsung Galaxy Watch debugging instructions](https://developer.samsung.com/galaxy-watch-tizen/testing-your-app-on-galaxy-watch.html).
- [Home Assistant REST integration](https://www.home-assistant.io/integrations/rest/).
- A text editor supporting UTF-8 without BOM and LF line endings, a Windows PC, Home Assistant and a trusted local Wi-Fi network. No npm install or wearable SDK application build is required.

### 2. Prepare the watch

Enable debugging in Settings → About watch (menu names vary). If developer options are needed, tap the software version five times. Restart if required. Temporarily set Wi-Fi to Always On and connect to the same reachable network as the PC. Find the watch IP in its Wi-Fi settings; use a DHCP reservation if possible. Replace `WATCH_IP` everywhere with your own address. Do not forward ports on your router.

### 3. Connect and check compatibility

Open PowerShell. Set the following variables to your actual local folders and watch address. This is manual setup, not an installer.

```powershell
$Sdb = 'C:\path\to\tizen-studio\tools\sdb.exe'
$Project = 'C:\path\to\galaxy-watch-tizen-ha'
$WatchIP = 'WATCH_IP'
& $Sdb connect "${WatchIP}:26101"
& $Sdb devices
& $Sdb shell
```

Accept the debugging prompt on the watch. If more than one target is attached, disconnect the others before proceeding. Inside the watch shell, run these read-only checks:

```sh
id
ls -ld /home/owner/share /run/user/5001
ls -l /run/user/5001/bus
ls -l /usr/bin/node /bin/bash /usr/bin/udevadm /sbin/ip
cat /sys/class/backlight/s6e36w3x01-bl/brightness
cat /sys/class/power_supply/battery/capacity
cat /sys/class/power_supply/battery/status
cat /sys/class/power_supply/battery/temp
export XDG_RUNTIME_DIR=/run/user/5001
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/5001/bus
systemctl --user list-units
/usr/bin/node --version
```

Proceed only if the paths and user manager work and the shell can write to the project locations. Do not use root or change system permissions to force compatibility. Check that the four destination filenames and preference file do not already exist; if they do, stop and back up the existing installation before replacing anything.

```sh
ls -l /home/owner/share/watch-server.js /home/owner/share/ha-watch-control.sh /home/owner/share/ha-monitor-enabled /home/owner/.config/systemd/user/ha-watch.service /home/owner/.config/systemd/user/ha-watch-control.service
mkdir -p /home/owner/.config/systemd/user
exit
```

### 4. Transfer the four source files

Save the source files from the code blocks below (or extract the project archive) into the `watch` directory under `$Project`. The shell script must use LF line endings. In PowerShell:

```powershell
& $Sdb push "$Project\watch\watch-server.js" /home/owner/share/watch-server.js
& $Sdb push "$Project\watch\ha-watch-control.sh" /home/owner/share/ha-watch-control.sh
& $Sdb push "$Project\watch\ha-watch.service" /home/owner/.config/systemd/user/ha-watch.service
& $Sdb push "$Project\watch\ha-watch-control.service" /home/owner/.config/systemd/user/ha-watch-control.service
& $Sdb shell
```

If direct transfer into the hidden directory fails, transfer the two service files into `/home/owner/share/` first, then copy them into `/home/owner/.config/systemd/user/` from the watch shell. Stop on any failed transfer.

### 5. Initialize monitoring

Run inside the watch shell. The preference file is explicitly initialized to 1 on a fresh installation because the controller otherwise derives the preference from the telemetry unit's existing enabled state. Do not overwrite an existing preference when upgrading.

```sh
export XDG_RUNTIME_DIR=/run/user/5001
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/5001/bus
chmod 755 /home/owner/share/ha-watch-control.sh
/bin/bash -n /home/owner/share/ha-watch-control.sh
/usr/bin/node --check /home/owner/share/watch-server.js
printf '1\n' > /home/owner/share/ha-monitor-enabled
systemctl --user daemon-reload
systemctl --user enable ha-watch-control.service
systemctl --user start ha-watch-control.service
systemctl --user status ha-watch-control.service
systemctl --user status ha-watch.service
```

Do not enable the HTTP unit separately: the controller disables its independent startup and manages it. If Node on your firmware does not support `--check`, verify the version and use service logs to check for syntax errors. Do not continue after an actual syntax error.

### 6. Verify the HTTP API

With Wi-Fi connected and monitoring enabled, open `http://WATCH_IP:8765/` in a browser on the trusted network. Or exit the shell and run in PowerShell:

```powershell
Invoke-RestMethod "http://${WatchIP}:8765/"
```

Expect JSON fields `model`, `battery`, `status`, `temperature`, `uptime`. Missing readable data may be null. Uptime is in seconds; temperature is the battery reading divided by ten, not ambient or skin temperature. Return Wi-Fi to Auto if desired; the API is then only available while the watch actually maintains Wi-Fi connectivity.
