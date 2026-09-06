#!/bin/sh
# INSTALL — Debian/Ubuntu
#   sudo cp motd-stats.sh /etc/update-motd.d/99-stats
#   sudo chmod +x /etc/update-motd.d/99-stats
#
# INSTALL — Alpine
#   sudo cp motd.sh /etc/profile.d/motd.sh
#   sudo chmod +x /etc/profile.d/motd.sh

if [ -t 1 ]; then
    C_RESET="\033[0m"; C_BOLD="\033[1m"
    C_GREEN="\033[32m"; C_YELLOW="\033[33m"; C_RED="\033[31m"; C_CYAN="\033[36m"
else
    C_RESET=""; C_BOLD=""; C_GREEN=""; C_YELLOW=""; C_RED=""; C_CYAN=""
fi

bar() {
    pct=$1; width=20
    [ "$pct" -gt 100 ] && pct=100
    filled=$(( pct * width / 100 ))
    empty=$(( width - filled ))
    printf '['
    i=0; while [ $i -lt $filled ]; do printf '#'; i=$((i+1)); done
    i=0; while [ $i -lt $empty ]; do printf '.'; i=$((i+1)); done
    printf ']'
}

color_for_pct() {
    if [ "$1" -ge 85 ]; then printf '%s' "$C_RED"
    elif [ "$1" -ge 60 ]; then printf '%s' "$C_YELLOW"
    else printf '%s' "$C_GREEN"
    fi
}

HOST=$(hostname)
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS_NAME="$PRETTY_NAME"
else
    OS_NAME="$(uname -s)"
fi
KERNEL=$(uname -r)
UPTIME=$(uptime -p 2>/dev/null || awk '{d=int($1/86400); h=int(($1%86400)/3600); m=int(($1%3600)/60); printf "up %dd %dh %dm", d, h, m}' /proc/uptime)
LOAD=$(awk '{print $1", "$2", "$3}' /proc/loadavg)

IP_ADDR=""
if command -v ip >/dev/null 2>&1; then
    IP_ADDR=$(ip -4 addr show scope global 2>/dev/null | awk '/inet /{print $2}' | cut -d/ -f1 | head -n1)
fi
[ -z "$IP_ADDR" ] && command -v hostname >/dev/null 2>&1 && IP_ADDR=$(hostname -i 2>/dev/null | awk '{print $1}')

read_cpu() {
    set -- $(grep '^cpu ' /proc/stat); shift
    idle=$4; total=0
    for v in "$@"; do total=$((total + v)); done
    echo "$idle $total"
}
set -- $(read_cpu); idle1=$1; total1=$2
sleep 1
set -- $(read_cpu); idle2=$1; total2=$2
diff_idle=$((idle2 - idle1))
diff_total=$((total2 - total1))
[ "$diff_total" -eq 0 ] && diff_total=1
CPU_PCT=$(( (100 * (diff_total - diff_idle)) / diff_total ))
CPU_CORES=$(grep -c ^processor /proc/cpuinfo)

MEM_TOTAL_KB=$(awk '/MemTotal/{print $2}' /proc/meminfo)
MEM_AVAIL_KB=$(awk '/MemAvailable/{print $2}' /proc/meminfo)
MEM_USED_KB=$((MEM_TOTAL_KB - MEM_AVAIL_KB))
MEM_PCT=$(( MEM_USED_KB * 100 / MEM_TOTAL_KB ))
MEM_TOTAL_MB=$((MEM_TOTAL_KB / 1024))
MEM_USED_MB=$((MEM_USED_KB / 1024))

DISK_INFO=$(df -P / | awk 'NR==2{gsub("%","",$5); print $3" "$2" "$5}')
DISK_USED=$(echo "$DISK_INFO" | awk '{print $1}')
DISK_TOTAL=$(echo "$DISK_INFO" | awk '{print $2}')
DISK_PCT=$(echo "$DISK_INFO" | awk '{print $3}')
DISK_USED_H=$(df -h / | awk 'NR==2{print $3}')
DISK_TOTAL_H=$(df -h / | awk 'NR==2{print $2}')

CONTAINER_LINE=""
if command -v docker >/dev/null 2>&1 && docker info >/dev/null 2>&1; then
    RUNNING=$(docker ps -q 2>/dev/null | wc -l | tr -d ' ')
    TOTAL=$(docker ps -aq 2>/dev/null | wc -l | tr -d ' ')
    CONTAINER_LINE="Docker: ${RUNNING}/${TOTAL} running"
elif command -v podman >/dev/null 2>&1; then
    RUNNING=$(podman ps -q 2>/dev/null | wc -l | tr -d ' ')
    TOTAL=$(podman ps -aq 2>/dev/null | wc -l | tr -d ' ')
    CONTAINER_LINE="Podman: ${RUNNING}/${TOTAL} running"
fi

UPDATES_LINE=""
if command -v apk >/dev/null 2>&1; then
    UPD=$(apk list -u 2>/dev/null | wc -l | tr -d ' ')
    UPDATES_LINE="apk: ${UPD} update(s) pending"
elif command -v apt >/dev/null 2>&1; then
    UPD=$(apt list --upgradable 2>/dev/null | grep -c upgradable)
    UPDATES_LINE="apt: ${UPD} update(s) pending"
fi

CPU_COLOR=$(color_for_pct "$CPU_PCT")
MEM_COLOR=$(color_for_pct "$MEM_PCT")
DISK_COLOR=$(color_for_pct "$DISK_PCT")

printf "\n"
printf "%b%s%b  ::  %s\n" "${C_BOLD}${C_CYAN}" "$HOST" "$C_RESET" "$OS_NAME"
printf "Kernel: %s | %s | Load: %s\n" "$KERNEL" "$UPTIME" "$LOAD"
[ -n "$IP_ADDR" ] && printf "IP: %s\n" "$IP_ADDR"
printf -- "------------------------------------------------------------\n"
printf "CPU  (%sc)  %b %3s%%\n" "$CPU_CORES" "${CPU_COLOR}$(bar "$CPU_PCT")${C_RESET}" "$CPU_PCT"
printf "RAM       %b %3s%%  (%s / %s MB)\n" "${MEM_COLOR}$(bar "$MEM_PCT")${C_RESET}" "$MEM_PCT" "$MEM_USED_MB" "$MEM_TOTAL_MB"
printf "Disk      %b %3s%%  (%s / %s)\n" "${DISK_COLOR}$(bar "$DISK_PCT")${C_RESET}" "$DISK_PCT" "$DISK_USED_H" "$DISK_TOTAL_H"
[ -n "$CONTAINER_LINE" ] && printf "%s\n" "$CONTAINER_LINE"
[ -n "$UPDATES_LINE" ] && printf "%b%s%b\n" "$C_YELLOW" "$UPDATES_LINE" "$C_RESET"
printf -- "------------------------------------------------------------\n\n"