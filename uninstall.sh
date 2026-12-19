#!/usr/bin/env bash
set -eu
if (( EUID != 0 )); then
    printf 'Run this script as root.\n' >&2
    exit 1
fi
systemctl disable --now dashboard.service
rm -f /etc/systemd/system/dashboard.service /usr/local/bin/dash.sh
systemctl daemon-reload
systemctl enable --now getty@tty1.service
