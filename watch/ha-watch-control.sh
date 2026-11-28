#!/bin/bash

export XDG_RUNTIME_DIR=/run/user/5001
export DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/5001/bus

BRIGHTNESS="/sys/class/backlight/s6e36w3x01-bl/brightness"
PREF="/home/owner/share/ha-monitor-enabled"
LOG="/home/owner/share/ha-control.log"
SERVICE="ha-watch.service"

sequence=""
last=""
started=0
cooldown=0

log() {
    echo "$(date) $*" >> "$LOG"
}

wifi_connected() {
    [ "$(cat /sys/class/net/wlan0/carrier 2>/dev/null)" = "1" ] &&
    /sbin/ip -4 addr show dev wlan0 2>/dev/null |
        grep -q 'inet .*scope global'
}

reconcile() {
    if [ "$(cat "$PREF" 2>/dev/null)" = "1" ] && wifi_connected; then
        if ! systemctl --user is-active --quiet "$SERVICE"; then
            if systemctl --user start "$SERVICE"; then
                log "HTTP server STARTED"
            else
                log "HTTP server START failed"
            fi
        fi
    else
        if systemctl --user is-active --quiet "$SERVICE"; then
            if systemctl --user stop "$SERVICE"; then
                log "HTTP server STOPPED"
            else
                log "HTTP server STOP failed"
            fi
        fi
    fi
}

brightness_event() {
    value=$(cat "$BRIGHTNESS" 2>/dev/null)
    now=$(date +%s)

    [ "$now" -lt "$cooldown" ] && return

    case "$value" in
        1) level="L" ;;
        100) level="H" ;;
        *) return ;;
    esac

    if [ $((now - started)) -gt 15 ]; then
        sequence=""
        last=""
    fi

    [ "$level" = "$last" ] && return

    if [ -z "$sequence" ]; then
        started=$now
    fi

    sequence="${sequence}${level}"
    last="$level"

    case "$sequence" in
        LHL)
            echo 0 > "$PREF"
            log "Manual monitoring DISABLED"
            reconcile
            ;;
        HLH)
            echo 1 > "$PREF"
            log "Manual monitoring ENABLED"
            reconcile
            ;;
        *) return ;;
    esac

    sequence=""
    last=""
    cooldown=$((now + 20))
}

# Preserve the existing monitoring preference during migration.
if [ ! -f "$PREF" ]; then
    if systemctl --user is-enabled --quiet "$SERVICE"; then
        echo 1 > "$PREF"
    else
        echo 0 > "$PREF"
    fi
fi

# The controller now manages HTTP server startup.
systemctl --user disable "$SERVICE" || exit 1

log "Controller started; preference=$(cat "$PREF")"

# Merge brightness and network events into one event queue.
{
    /usr/bin/udevadm monitor --kernel --property --subsystem-match=backlight |
    while IFS= read -r line; do
        case "$line" in
            SOURCE=sysfs) echo BRIGHTNESS ;;
        esac
    done &
    brightness_pid=$!

    /sbin/ip monitor link address |
    while IFS= read -r line; do
        case "$line" in
            *wlan0*) echo WIFI ;;
        esac
    done &
    wifi_pid=$!

    echo INITIAL

    # Restart the controller if either event pipeline exits.
    while kill -0 "$brightness_pid" 2>/dev/null &&
          kill -0 "$wifi_pid" 2>/dev/null; do
        sleep 60
    done

    echo LISTENER_FAILED
    kill "$brightness_pid" "$wifi_pid" 2>/dev/null

} | while IFS= read -r event; do
    case "$event" in
        BRIGHTNESS) brightness_event ;;
        WIFI|INITIAL) reconcile ;;
        LISTENER_FAILED) exit 1 ;;
    esac
done

exit 1
