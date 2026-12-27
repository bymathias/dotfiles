#!/bin/bash
# Pending pacman updates for waybar. Uses checkupdates (pacman-contrib):
# syncs a temporary copy of the databases, never touches the real ones.

count=$(checkupdates 2>/dev/null | wc -l)

if (( count > 0 )); then
    echo "{\"text\": \"$count\", \"alt\": \"has-updates\", \"class\": \"has-updates\", \"tooltip\": \"$count updates: sudo pacman -Syu\"}"
else
    echo "{\"text\": \"\", \"alt\": \"updated\", \"class\": \"updated\", \"tooltip\": \"System up to date\"}"
fi
