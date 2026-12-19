#!/usr/bin/env bash
set -u

services=(pve-cluster pvedaemon pveproxy pvestatd sshd cron)
if [[ -r /etc/pve-dashboard.conf ]]; then
    while IFS= read -r service || [[ -n $service ]]; do
        [[ $service =~ ^[a-zA-Z0-9_.@:-]+$ ]] && services+=("$service")
    done < /etc/pve-dashboard.conf
fi

green=$'\033[32m'
red=$'\033[31m'
grey=$'\033[90m'
reset=$'\033[0m'

frame=''
count=0
height=24
add_line() {
    local text color=${2-}
    (( count < height )) || return 0
    text=$(printf '%s' "$1" | LC_ALL=C tr -cd '\40-\176')
    text=${text:0:79}
    frame+="${color}${text}${color:+$reset}"$'\n'
    ((count+=1))
}
add_service() {
    local service=$1 marker color
    (( count < height )) || return 0
    if systemctl is-active --quiet -- "$service" 2>/dev/null; then
        marker='●'; color=$green
    else
        marker='○'; color=$red
    fi
    service=$(printf '%s' "$service" | LC_ALL=C tr -cd '\40-\176')
    frame+="${color}${marker}${reset} ${service:0:77}"$'\n'
    ((count+=1))
}
render() {
    local host ip version up memory disk service output line status color
    frame=''; count=0
    height=$(tput lines 2>/dev/null || printf '24')
    [[ $height =~ ^[0-9]+$ ]] && (( height > 0 )) || height=24
    host=$(hostname 2>/dev/null || printf 'unknown')
    ip=$(hostname -I 2>/dev/null || :); ip=${ip%% *}; ip=${ip:-unknown}
    version=''
    if command -v pveversion >/dev/null 2>&1; then
        version=$(pveversion 2>/dev/null || :)
    fi
    add_line "$host  $ip${version:+  $version}"
    up=$(uptime -p 2>/dev/null || uptime 2>/dev/null || :)
    # uptime -p omits load average, so get it separately.
    output=$(uptime 2>/dev/null || :)
    [[ $output == *'load average:'* ]] && up+=" | load ${output##*load average: }"
    memory=$(free -m 2>/dev/null | awk '/^Mem:/ {printf "%s/%s MB", $3, $2}' || :)
    disk=$(df -h / 2>/dev/null | awk 'NR==2 {printf "%s/%s %s", $3, $2, $5}' || :)
    add_line "$up"
    add_line "RAM ${memory:-unknown} | root ${disk:-unknown}"
    add_line 'Services:'
    for service in "${services[@]}"; do add_service "$service"; done
    for service in qm pct; do
        command -v "$service" >/dev/null 2>&1 || continue
        if [[ $service == qm ]]; then add_line 'VMs:'; else add_line 'Containers:'; fi
        output=$($service list 2>/dev/null || :)
        while IFS= read -r line; do
            color=''
            status=" $line "
            [[ $status == *' running '* ]] && color=$green
            [[ $status == *' stopped '* ]] && color=$grey
            add_line "$line" "$color"
        done <<< "$output"
    done
    if command -v systemctl >/dev/null 2>&1; then
        add_line 'Failed units:'
        output=$(systemctl --failed --no-legend --no-pager --plain 2>/dev/null | head -n 5 || :)
        if [[ -n $output ]]; then
            while IFS= read -r line; do add_line "$line" "$red"; done <<< "$output"
        fi
    fi
}

if [[ ${1:-} == --once ]]; then
    render
    printf '%s' "$frame"
    exit 0
fi
setterm -blank 0 -powersave off 2>/dev/null || :
while :; do
    render
    clear
    printf '%s' "$frame"
    sleep 5
done
