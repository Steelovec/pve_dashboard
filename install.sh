#!/usr/bin/env bash
set -eu
if (( EUID != 0 )); then
    printf 'Run this script as root.\n' >&2
    exit 1
fi
cd "$(dirname "$0")"
install -m 755 dash.sh /usr/local/bin/dash.sh
install -m 644 dashboard.service /etc/systemd/system/dashboard.service
systemctl daemon-reload
systemctl disable --now getty@tty1.service
systemctl enable --now dashboard.service
printf 'A normal login remains available on tty2 (Ctrl+Alt+F2).\n'
