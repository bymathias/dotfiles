#!/usr/bin/env bash
# rclone bisync status for waybar. One systemd user timer per folder
# (rclone-bisync@<dir>.timer, see the nuxy guide §11.7). Prints nothing when
# no timer is enabled, so the module hides itself on machines without sync.
#   cloud-sync.sh          status JSON for waybar
#   cloud-sync.sh --now    start a sync of every enabled folder

dirs=(Documents Images Pictures)

enabled=()
for d in "${dirs[@]}"; do
    systemctl --user -q is-enabled "rclone-bisync@$d.timer" 2>/dev/null && enabled+=("$d")
done
(( ${#enabled[@]} )) || exit 0

if [[ ${1-} == --now ]]; then
    for d in "${enabled[@]}"; do
        systemctl --user start --no-block "rclone-bisync@$d.service"
    done
    exit 0
fi

syncing=0 failed=0 tooltip=""
for d in "${enabled[@]}"; do
    unit="rclone-bisync@$d.service"
    state=$(systemctl --user show -P ActiveState "$unit")
    last=$(systemctl --user show -P ExecMainExitTimestamp "$unit")
    case $state in
        activating|active) syncing=1; status="syncing" ;;
        failed)            failed=1;  status="FAILED: journalctl --user -u $unit" ;;
        *)                 status="ok${last:+, last ${last#* }}" ;;
    esac
    tooltip+="$d: $status\n"
done
tooltip+="Click to sync now"

if (( syncing )); then
    alt=syncing
elif (( failed )); then
    alt=failed
else
    alt=idle
fi
printf '{"text": "", "alt": "%s", "class": "%s", "tooltip": "%s"}\n' "$alt" "$alt" "$tooltip"
