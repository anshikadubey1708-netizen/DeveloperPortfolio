#!/usr/bin/env bash
#
# system_info.sh
# ---------------------------------------------------------------------------
# Beginner Developer Ecosystem - Linux module (Q1 / CO1)
#
# What it does
#   Collects a readable snapshot of the Linux machine it runs on:
#     - OS distribution, kernel and architecture
#     - current user, hostname, shell and groups
#     - uptime, boot time and load average
#     - CPU model and core count
#     - memory usage
#     - disk usage
#     - files in this project folder
#
# Usage
#   ./system_info.sh                  # prints the report and writes system_profile.txt
#   ./system_info.sh my_report.txt    # writes to a custom file instead
#   bash system_info.sh               # works even if the file is not executable
#
# Notes
#   * Read-only: the script never changes system configuration.
#   * Every command has a fallback so it still works on minimal Linux images.
# ---------------------------------------------------------------------------

set -uo pipefail

# Folder this script lives in, so the report lands next to the script no matter
# where the user runs it from.
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
OUTPUT="${1:-${SCRIPT_DIR}/system_profile.txt}"

# ---------------------------------------------------------------- helpers ----
section() {
    echo
    echo "==================================================================="
    echo " $*"
    echo "==================================================================="
}

kv() { # kv "Label" "value"
    printf '%-16s: %s\n' "$1" "$2"
}

# ---------------------------------------------------------------- report -----
# Everything inside the braces is piped through tee, so the same text appears
# on screen and is saved to $OUTPUT at the same time.
{
    echo "LINUX SYSTEM PROFILE"
    echo "Generated: $(date '+%Y-%m-%d %H:%M:%S %Z (%z)')"
    echo "Report file: ${OUTPUT}"

    section "1. OPERATING SYSTEM"
    if [ -r /etc/os-release ]; then
        # shellcheck disable=SC1091
        . /etc/os-release
        kv "Distribution" "${PRETTY_NAME:-${NAME:-unknown}}"
        kv "Version ID" "${VERSION_ID:-n/a}"
    else
        kv "Distribution" "$(uname -o 2>/dev/null || echo unknown)"
    fi
    kv "Kernel" "$(uname -sr)"
    kv "Architecture" "$(uname -m)"
    kv "Hostname" "$(hostname 2>/dev/null || cat /etc/hostname 2>/dev/null || echo unknown)"

    section "2. CURRENT USER"
    kv "Username" "$(id -un 2>/dev/null || whoami)"
    kv "User ID" "$(id -u 2>/dev/null || echo n/a)"
    kv "Home folder" "${HOME:-n/a}"
    kv "Login shell" "${SHELL:-n/a}"
    kv "Groups" "$(id -Gn 2>/dev/null || echo n/a)"
    kv "Sessions" "$(who 2>/dev/null | wc -l) active login session(s)"

    section "3. UPTIME AND LOAD"
    kv "Uptime" "$(uptime -p 2>/dev/null || uptime 2>/dev/null || echo unknown)"
    BOOT_TIME="$(uptime -s 2>/dev/null || true)"
    if [ -z "${BOOT_TIME}" ]; then
        BOOT_TIME="$(who -b 2>/dev/null | awk '{$1=""; sub(/^ /,""); print}')"
    fi
    [ -n "${BOOT_TIME}" ] || BOOT_TIME="unknown"
    kv "Booted at" "${BOOT_TIME}"
    kv "Load (1/5/15m)" "$(awk '{print $1", "$2", "$3}' /proc/loadavg 2>/dev/null || echo n/a)"
    kv "Running since" "$(ps -p 1 -o lstart= 2>/dev/null || echo unknown)"

    section "4. CPU"
    CPU_MODEL="$(awk -F': ' '/model name/ {print $2; exit}' /proc/cpuinfo 2>/dev/null)"
    [ -n "${CPU_MODEL:-}" ] || CPU_MODEL="$(lscpu 2>/dev/null | awk -F': +' '/Model name/ {print $2; exit}')"
    kv "Model" "${CPU_MODEL:-unknown}"
    kv "Logical cores" "$(nproc 2>/dev/null || grep -c '^processor' /proc/cpuinfo 2>/dev/null || echo n/a)"
    kv "Architecture" "$(uname -m)"

    section "5. MEMORY"
    if command -v free >/dev/null 2>&1; then
        free -h
        echo
        free -m | awk 'NR==2 {
            used=$3; total=$2;
            printf "Memory used: %s MB of %s MB (%.1f%%)\n", used, total, (total>0 ? used*100/total : 0)
        }'
        free -m | awk 'NR==3 {
            used=$3; total=$2;
            printf "Swap used  : %s MB of %s MB\n", used, total
        }'
    else
        awk '/MemTotal|MemAvailable|SwapTotal|SwapFree/ {printf "%-14s %s kB\n", $1, $2}' /proc/meminfo 2>/dev/null || echo "Memory info unavailable"
    fi

    section "6. DISK USAGE"
    # Hide container pseudo-mounts so only real disks show up.
    df -h -x tmpfs -x devtmpfs -x squashfs 2>/dev/null \
        | awk 'NR==1 || $6 !~ /^(\/init|\/usr\/lib|\/usr\/src|\/mnt\/wslg)/' || df -h
    echo
    echo "Project folder (${SCRIPT_DIR}):"
    df -h "${SCRIPT_DIR}" 2>/dev/null | tail -n +2

    section "7. TOP 5 DIRECTORIES BY SIZE IN \$HOME"
    du -sh "${HOME}"/* 2>/dev/null | sort -rh | head -n 5 || echo "Not available"

    section "8. FILES IN THIS PROJECT FOLDER"
    ls -lhA "${SCRIPT_DIR}" 2>/dev/null || ls -l "${SCRIPT_DIR}"

    section "9. NETWORK INTERFACES"
    if command -v ip >/dev/null 2>&1; then
        ip -brief address 2>/dev/null || ip addr show 2>/dev/null
    else
        hostname -I 2>/dev/null || echo "ip command not available"
    fi

    section "10. TOOLCHECK"
    for tool in bash git python3 python curl wget tar; do
        if command -v "$tool" >/dev/null 2>&1; then
            printf '%-10s %s\n' "$tool" "$(command -v "$tool")"
        else
            printf '%-10s %s\n' "$tool" "not installed"
        fi
    done

    echo
    echo "End of report - generated by Linux/system_info.sh"
} 2>&1 | tee "${OUTPUT}"

echo
echo "Saved report to: ${OUTPUT}"
