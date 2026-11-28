## Research notes


The Node.js server reads sysfs battery files and `/proc/uptime` synchronously on every HTTP request. It has no timer for collecting telemetry and no external npm dependencies. The controller listens to kernel backlight events and `ip monitor link address` events for `wlan0`. Wi-Fi readiness requires carrier 1 and a global IPv4 address. It reconciles service state initially and on relevant network events or recognized gestures. The 60-second loop checks whether the listener pipelines are alive; it does not poll battery or reconcile service state every minute.

The preference is stored in `/home/owner/share/ha-monitor-enabled`. A value of 1 permits monitoring when Wi-Fi is connected, 0 disables it. The controller disables independent startup of the HTTP service. Its own unit restarts after failure (10 seconds); the HTTP unit restarts on failure (15 seconds).

To disable monitoring, change brightness to minimum → maximum → minimum (raw values 1, 100, 1). To enable, maximum → minimum → maximum. Complete the three recognized alternating levels within 15 seconds. Intermediate brightness values are ignored. Repeated identical recognized levels are ignored. After a recognized gesture, wait 20 seconds before another. If the first level is already selected, move away and back so an actual brightness event occurs. Automatic brightness or differing firmware brightness scales may affect recognition.



No controlled battery-drain measurements are included. The architecture avoids periodic telemetry reads on the watch, but the background processes, 60-second listener checks, Wi-Fi and HTTP requests may still affect battery life. The configured five-minute interval is a starting point, not a measured optimum. The listener health check is not a guarantee that every event is received. Automatic startup depends on the firmware's user systemd manager. The controller and API were recovered from a working device; a clean-install and cross-model test are still needed.
