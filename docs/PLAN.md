# PVE dashboard implementation plan

Goal: provide a read-only Proxmox status display on tty1, with reversible installation.

1. Add `tests/test-dashboard.sh` first. Exercise a single frame with missing Proxmox commands, check 80-column output, and validate escape sequences. Run it before implementation to confirm it fails.
2. Implement `dash.sh`: collect system and optional Proxmox data, render bounded lines with ANSI colours, and refresh every five seconds. Run the tests on non-Proxmox Linux.
3. Add `dashboard.service`, `install.sh`, `uninstall.sh`, and `README.md`. Review tty ownership, root checks, and undo behaviour.
4. Run all tests and ShellCheck on every shell script; run `systemd-analyze verify dashboard.service` if available. Review the diff for unsafe or non-read-only dashboard operations and commit small logical changes.
