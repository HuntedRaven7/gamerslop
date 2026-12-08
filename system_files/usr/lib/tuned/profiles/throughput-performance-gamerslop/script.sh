#!/bin/bash

. /usr/lib/tuned/functions

start() {
    [[ $(uname -r) == *-cachyos-eac ]] && return 0
    [ "$(/usr/bin/systemctl is-enabled scx_loader.service 2>/dev/null)" = "enabled" ] && /usr/bin/scxctl switch --mode gaming
    return 0
}

stop() {
    return 0
}

process "$@"
