#!/bin/bash

entries="Lock\nLogout\nSuspend\nReboot\nShutdown"
selected=$(echo -e "$entries" | fuzzel --dmenu --prompt "Power: " --lines 5 | awk '{print tolower($1)}')

case $selected in
    lock)
        swaylock -f;;
    logout)
        niri msg action quit --skip-confirmation;;
    suspend)
        systemctl suspend;;
    reboot)
        systemctl reboot;;
    shutdown)
        systemctl poweroff;;
esac
