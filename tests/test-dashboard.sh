#!/usr/bin/env bash
set -eu
root=$(cd "$(dirname "$0")/.." && pwd)
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir "$tmp/bin"
for cmd in qm pct pveversion systemctl free df hostname uptime; do
    cat > "$tmp/bin/$cmd" <<'STUB'
#!/usr/bin/env bash
case ${0##*/} in
    qm) printf 'VMID NAME STATUS MEM(MB) BOOTDISK(GB) PID\n101 example running 1024 20 123\n103 a-very-long-virtual-machine-name-that-exceeds-the-width-of-an-eighty-column-terminal running 2048 100 123\n' ;;
    pct) printf 'VMID Status Lock Name\n102 stopped - container\n' ;;
    pveversion) printf 'pve-manager/8.0\n' ;;
    systemctl) if [ "${1:-}" = --failed ]; then printf 'broken.service loaded failed failed test\n'; else exit 0; fi ;;
    free) printf '              total used free\nMem: 8000 3000 5000\n' ;;
    df) printf 'Filesystem 1K-blocks Used Available Use%% Mounted on\n/dev/test 10000 4000 6000 40%% /\n' ;;
    hostname) if [ "${1:-}" = -I ]; then printf '192.0.2.1 192.0.2.2\n'; else printf 'test-host\n'; fi ;;
    uptime) printf 'up 2 days, load average: 0.01, 0.02, 0.03\n' ;;
esac
STUB
    chmod +x "$tmp/bin/$cmd"
done
export PATH="$tmp/bin:$PATH" TERM=linux
bash "$root/dash.sh" --once > "$tmp/frame"
grep -Fq "$(printf '\033[32m')" "$tmp/frame" || { printf 'Missing green colour\n' >&2; exit 1; }
grep -Fq "$(printf '\033[90m')" "$tmp/frame" || { printf 'Missing grey colour\n' >&2; exit 1; }
for expected in 'test-host' '192.0.2.1' 'pve-manager/8.0' 'VMs' 'Containers' 'example' 'container' 'broken.service'; do
    grep -Fq "$expected" "$tmp/frame" || { printf 'Missing: %s\n' "$expected" >&2; exit 1; }
done
# Strip only SGR colour sequences; any remaining escape or control byte fails.
LC_ALL=C sed $'s/\033\\[\\(0\\|31\\|32\\|90\\)m//g' "$tmp/frame" > "$tmp/plain"
if LC_ALL=C grep -q "$(printf '\033')" "$tmp/plain"; then
    printf 'Unexpected escape sequence\n' >&2; exit 1
fi
if LC_ALL=C grep -q '[[:cntrl:]]' "$tmp/plain"; then
    printf 'Unexpected control character\n' >&2; exit 1
fi
if LC_ALL=C awk 'length($0) > 80 { exit 1 }' "$tmp/plain"; then :; else
    printf 'Line exceeds 80 columns\n' >&2; exit 1
fi
rm "$tmp/bin/qm" "$tmp/bin/pct" "$tmp/bin/pveversion"
bash "$root/dash.sh" --once > "$tmp/missing"
if grep -Eq 'VMs|Containers|pve-manager' "$tmp/missing"; then
    printf 'Missing commands were not skipped\n' >&2; exit 1
fi
printf 'Dashboard tests passed\n'
