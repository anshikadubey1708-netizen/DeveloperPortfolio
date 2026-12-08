#!/usr/bin/env bash
#
# sys_monitor.sh
# ---------------------------------------------------------------------------
# Beginner Developer Ecosystem - Shell Scripting module (Q2 / CO2)
#
# What it does
#   Checks three health signals and reports OK / WARNING / CRITICAL:
#     1. CPU utilisation  - sampled from /proc/stat over 1 second
#     2. Memory usage     - taken from /proc/meminfo
#     3. Disk usage       - taken from df for a chosen path
#   The script is read-only and prints a summary with a non-zero exit code when
#   a critical threshold is crossed, so cron or CI can react to it.
#
# Usage
#   ./sys_monitor.sh                       # check / with default thresholds
#   ./sys_monitor.sh /home                 # check another path for disk usage
#   CPU_THRESHOLD=70 MEM_THRESHOLD=80 ./sys_monitor.sh
#   ./sys_monitor.sh --path /var --cpu 90 --mem 90 --disk 95
#
# Exit codes
#   0 = all checks healthy
#   1 = at least one WARNING, no critical
#   2 = at least one CRITICAL
#   3 = bad usage
# ---------------------------------------------------------------------------

set -uo pipefail

# --------------------------------------------------------------- settings ----
CHECK_PATH="/"
CPU_THRESHOLD="${CPU_THRESHOLD:-80}"
MEM_THRESHOLD="${MEM_THRESHOLD:-85}"
DISK_THRESHOLD="${DISK_THRESHOLD:-90}"
SAMPLE_SECONDS=1
WORST=0   # 0 = ok, 1 = warning, 2 = critical

# ------------------------------------------------------------- arguments -----
while [ $# -gt 0 ]; do
    case "$1" in
        --path) CHECK_PATH="${2:-}"; shift 2 ;;
        --cpu)  CPU_THRESHOLD="${2:-}"; shift 2 ;;
        --mem)  MEM_THRESHOLD="${2:-}"; shift 2 ;;
        --disk) DISK_THRESHOLD="${2:-}"; shift 2 ;;
        -h|--help)
            sed -n '2,30p' "$0" | sed 's/^# \{0,1\}//'
            exit 0
            ;;
        -*)
            echo "Unknown option: $1 (try --help)" >&2
            exit 3
            ;;
        *) CHECK_PATH="$1"; shift ;;
    esac
done

if [ ! -e "${CHECK_PATH}" ]; then
    echo "ERROR: path does not exist: ${CHECK_PATH}" >&2
    exit 3
fi

for value in "${CPU_THRESHOLD}" "${MEM_THRESHOLD}" "${DISK_THRESHOLD}"; do
    case "${value}" in
        ''|*[!0-9]*) echo "ERROR: thresholds must be whole numbers" >&2; exit 3 ;;
    esac
done

# ----------------------------------------------------------------- colour ----
# Colours only when writing to a terminal, so redirected logs stay clean.
if [ -t 1 ]; then
    RED=$'\033[31m'; YELLOW=$'\033[33m'; GREEN=$'\033[32m'; BOLD=$'\033[1m'; RESET=$'\033[0m'
else
    RED=""; YELLOW=""; GREEN=""; BOLD=""; RESET=""
fi

status_line() { # status_line "label" value percent threshold
    local label="$1" value="$2" percent="$3" threshold="$4" colour="" state="OK"
    if [ "${percent}" -ge "${threshold}" ]; then
        colour="${RED}"; state="CRITICAL"; [ "${WORST}" -lt 2 ] && WORST=2
    elif [ "${percent}" -ge $((threshold - 10)) ]; then
        colour="${YELLOW}"; state="WARNING"; [ "${WORST}" -lt 1 ] && WORST=1
    else
        colour="${GREEN}"
    fi
    printf '  %-10s %-28s %s%s%s (%s%% / limit %s%%)\n' \
        "${label}" "${value}" "${colour}" "${state}" "${RESET}" "${percent}" "${threshold}"
}

echo "${BOLD}System health check - $(hostname 2>/dev/null || echo host) - $(date '+%Y-%m-%d %H:%M:%S')${RESET}"
echo "----------------------------------------------------------------"

# ------------------------------------------------------------------- CPU -----
# /proc/stat gives cumulative CPU jiffies. Two samples, one second apart,
# let us calculate the percentage of time the CPU was busy.
read_cpu() {
    awk '/^cpu / {
        idle=$5; total=0;
        for (i=2; i<=NF; i++) total+=$i;
        print idle, total
    }' /proc/stat
}

if [ -r /proc/stat ]; then
    read -r IDLE1 TOTAL1 <<< "$(read_cpu)"
    sleep "${SAMPLE_SECONDS}"
    read -r IDLE2 TOTAL2 <<< "$(read_cpu)"

    TOTAL_DIFF=$((TOTAL2 - TOTAL1))
    IDLE_DIFF=$((IDLE2 - IDLE1))
    if [ "${TOTAL_DIFF}" -gt 0 ]; then
        CPU_PERCENT=$(( (100 * (TOTAL_DIFF - IDLE_DIFF)) / TOTAL_DIFF ))
    else
        CPU_PERCENT=0
    fi
    CPU_CORES="$(nproc 2>/dev/null || echo 1)"
    status_line "CPU" "${CPU_PERCENT}% busy across ${CPU_CORES} core(s)" "${CPU_PERCENT}" "${CPU_THRESHOLD}"
else
    echo "  CPU        not available (/proc/stat missing)"
fi

# ---------------------------------------------------------------- memory -----
if [ -r /proc/meminfo ]; then
    MEM_TOTAL_KB="$(awk '/^MemTotal:/ {print $2}' /proc/meminfo)"
    MEM_AVAILABLE_KB="$(awk '/^MemAvailable:/ {print $2}' /proc/meminfo)"
    if [ -z "${MEM_AVAILABLE_KB}" ]; then
        # Older kernels have no MemAvailable; approximate with free + buffers + cache.
        MEM_FREE_KB="$(awk '/^MemFree:/ {print $2}' /proc/meminfo)"
        MEM_BUFFERS_KB="$(awk '/^Buffers:/ {print $2}' /proc/meminfo)"
        MEM_CACHED_KB="$(awk '/^Cached:/ {print $2}' /proc/meminfo)"
        MEM_AVAILABLE_KB=$(( ${MEM_FREE_KB:-0} + ${MEM_BUFFERS_KB:-0} + ${MEM_CACHED_KB:-0} ))
    fi

    if [ "${MEM_TOTAL_KB:-0}" -gt 0 ]; then
        MEM_USED_KB=$((MEM_TOTAL_KB - MEM_AVAILABLE_KB))
        MEM_PERCENT=$(( (100 * MEM_USED_KB) / MEM_TOTAL_KB ))
        MEM_USED_MB=$((MEM_USED_KB / 1024))
        MEM_TOTAL_MB=$((MEM_TOTAL_KB / 1024))
        status_line "Memory" "${MEM_USED_MB} MB of ${MEM_TOTAL_MB} MB used" "${MEM_PERCENT}" "${MEM_THRESHOLD}"
    fi

    SWAP_TOTAL_KB="$(awk '/^SwapTotal:/ {print $2}' /proc/meminfo)"
    SWAP_FREE_KB="$(awk '/^SwapFree:/ {print $2}' /proc/meminfo)"
    if [ "${SWAP_TOTAL_KB:-0}" -gt 0 ]; then
        SWAP_USED_KB=$((SWAP_TOTAL_KB - SWAP_FREE_KB))
        SWAP_PERCENT=$(( (100 * SWAP_USED_KB) / SWAP_TOTAL_KB ))
        printf '  %-10s %-28s %s%% used\n' "Swap" "$((SWAP_USED_KB / 1024)) MB of $((SWAP_TOTAL_KB / 1024)) MB" "${SWAP_PERCENT}"
    fi
else
    echo "  Memory     not available (/proc/meminfo missing)"
fi

# ------------------------------------------------------------------ disk -----
# -P gives POSIX one-line-per-filesystem output, easy to parse.
DISK_LINE="$(df -P "${CHECK_PATH}" 2>/dev/null | awk 'NR==2 {print $2, $3, $4, $5, $6}')"
if [ -n "${DISK_LINE}" ]; then
    read -r DISK_TOTAL DISK_USED DISK_FREE DISK_USE_PERCENT DISK_MOUNT <<< "${DISK_LINE}"
    DISK_PERCENT="${DISK_USE_PERCENT%\%}"
    DISK_USED_H="$(df -Ph "${CHECK_PATH}" 2>/dev/null | awk 'NR==2 {print $3}')"
    DISK_TOTAL_H="$(df -Ph "${CHECK_PATH}" 2>/dev/null | awk 'NR==2 {print $2}')"
    status_line "Disk" "${DISK_USED_H} of ${DISK_TOTAL_H} on ${DISK_MOUNT}" "${DISK_PERCENT}" "${DISK_THRESHOLD}"

    # Also show anything that is already above 80% so nothing hides.
    echo
    echo "  Filesystems above 80% usage:"
    # Skip squashfs/tmpfs pseudo-mounts (they are read-only and always look full).
    OTHER_FULL="$(df -P -x tmpfs -x devtmpfs -x squashfs 2>/dev/null \
        | awk 'NR>1 && $5+0 >= 80 && $6 !~ /^(\/init|\/usr\/lib|\/usr\/src|\/mnt\/wslg)/ \
               {print "    "$6" - "$5" used ("$3" of "$2")"}')"
    if [ -n "${OTHER_FULL}" ]; then
        echo "${OTHER_FULL}"
    else
        echo "    none"
    fi
else
    echo "  Disk       not available for ${CHECK_PATH}"
fi

# --------------------------------------------------------------- summary -----
echo "----------------------------------------------------------------"
case "${WORST}" in
    0) echo "${GREEN}${BOLD}RESULT: HEALTHY${RESET} - all metrics below warning thresholds." ;;
    1) echo "${YELLOW}${BOLD}RESULT: WARNING${RESET} - something is close to its limit, keep an eye on it." ;;
    2) echo "${RED}${BOLD}RESULT: CRITICAL${RESET} - at least one metric passed its threshold." ;;
esac

exit "${WORST}"
