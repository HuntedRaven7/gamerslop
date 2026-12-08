#!/bin/bash

. /usr/lib/tuned/functions

start() {
    [[ $(uname -r) == *-cachyos-eac ]] && return 0
    [ "$USB_AUTOSUSPEND" = 1 ] && enable_usb_autosuspend
    [ "$(/usr/bin/systemctl is-enabled scx_loader.service 2>/dev/null)" = "enabled" ] && /usr/bin/scxctl switch --mode powersave
    enable_wifi_powersave
    return 0
}

stop() {
    [ "$USB_AUTOSUSPEND" = 1 ] && disable_usb_autosuspend
    disable_wifi_powersave
    return 0
}

process "$@"
