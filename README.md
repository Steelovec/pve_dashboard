# PVE dashboard

A read-only Proxmox VE dashboard for the host's tty1 console. The screen refreshes every five seconds. A normal login remains available on tty2 with Ctrl+Alt+F2.

Install from this directory on the Proxmox host:

```sh
sudo bash install.sh
```

To undo the installation and restore tty1's login:

```sh
sudo bash uninstall.sh
```

Edit the `services` array at the top of `dash.sh` before installing to change the default services. To add services without editing the script, put one systemd service name per line in `/etc/pve-dashboard.conf`. The configuration is read when the dashboard starts.

Run `bash dash.sh --once` to print one frame, or `bash tests/test-dashboard.sh` to run the stubbed tests.
