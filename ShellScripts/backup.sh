#!/usr/bin/env bash
#
# backup.sh
# ---------------------------------------------------------------------------
# Beginner Developer Ecosystem - Shell Scripting module (Q2 / CO2)
#
# What it does
#   1. Takes a source folder and packs it into a timestamped .tar.gz archive.
#   2. Skips junk/derived files (.git, node_modules, __pycache__, *.tmp, ...).
#   3. Writes a SHA-256 checksum next to the archive so you can prove the copy
#      is intact later.
#   4. Verifies the archive can be listed before declaring success.
#   5. Rotates old backups, keeping only the newest N archives.
#   6. Logs every run to a log file (and to the screen).
#
# Usage
#   ./backup.sh                                  # backup the project root to ~/backups/developer-portfolio
#   ./backup.sh ~/projects/myapp                 # backup a specific folder
#   ./backup.sh ~/projects/myapp /mnt/usb/backups
#   KEEP=10 ./backup.sh                          # keep the last 10 archives instead of 5
#
# Exit codes
#   0 = backup created and verified
#   1 = bad usage / source folder missing
#   2 = archive could not be created or verified
# ---------------------------------------------------------------------------

set -uo pipefail

# --------------------------------------------------------------- settings ----
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Default source = the whole portfolio project (one level above this script).
SOURCE_DIR="${1:-$(cd "${SCRIPT_DIR}/.." && pwd)}"
BACKUP_DIR="${2:-${HOME}/backups/developer-portfolio}"
KEEP="${KEEP:-5}"          # how many archives to keep (0 = keep everything)
STAMP="$(date '+%Y%m%d-%H%M%S')"
NAME="$(basename "${SOURCE_DIR}")"
ARCHIVE="${BACKUP_DIR}/${NAME}_${STAMP}.tar.gz"
LOG_FILE="${BACKUP_DIR}/backup.log"

# ---------------------------------------------------------------- helpers ----
log() {
    # Timestamped log line, mirrored to stdout and appended to the log file.
    local line="[$(date '+%Y-%m-%d %H:%M:%S')] $*"
    printf '%s\n' "${line}" | tee -a "${LOG_FILE}"
}

die() {
    log "ERROR: $*"
    exit "${2:-1}"
}

# ------------------------------------------------------------ validation -----
if [ ! -d "${SOURCE_DIR}" ]; then
    echo "ERROR: source folder not found: ${SOURCE_DIR}" >&2
    echo "Usage: $0 [SOURCE_DIR] [BACKUP_DIR]" >&2
    exit 1
fi

# Resolve to an absolute path so the log is unambiguous.
SOURCE_DIR="$(cd "${SOURCE_DIR}" && pwd)"
mkdir -p "${BACKUP_DIR}" || die "cannot create backup folder ${BACKUP_DIR}" 2

log "Starting backup"
log "  Source      : ${SOURCE_DIR}"
log "  Destination : ${ARCHIVE}"
log "  Keep last   : ${KEEP} archive(s)"

# -------------------------------------------------------------- archive ------
# -c create, -z gzip, -f file, -p keep permissions.
# The --exclude patterns keep the archive small and avoid backing up caches.
tar -czpf "${ARCHIVE}" \
    --exclude='.git' \
    --exclude='node_modules' \
    --exclude='__pycache__' \
    --exclude='*.pyc' \
    --exclude='*.tmp' \
    --exclude='.DS_Store' \
    --exclude='Thumbs.db' \
    --exclude='backups' \
    -C "$(dirname "${SOURCE_DIR}")" "$(basename "${SOURCE_DIR}")" 2>>"${LOG_FILE}"

TAR_STATUS=$?
if [ "${TAR_STATUS}" -ne 0 ]; then
    # tar exit code 1 means "some files changed while reading" - usually harmless.
    if [ "${TAR_STATUS}" -eq 1 ] && [ -s "${ARCHIVE}" ]; then
        log "WARNING: tar reported changed files while reading (partial snapshot is still usable)"
    else
        die "tar failed with exit code ${TAR_STATUS}" 2
    fi
fi

# ------------------------------------------------------------- verify --------
if ! tar -tzf "${ARCHIVE}" >/dev/null 2>&1; then
    die "archive verification failed: ${ARCHIVE}" 2
fi
FILE_COUNT="$(tar -tzf "${ARCHIVE}" 2>/dev/null | wc -l | tr -d ' ')"
SIZE="$(du -h "${ARCHIVE}" | cut -f1)"

# SHA-256 checksum file, useful to detect corruption after copying to a USB
# stick or cloud drive.
if command -v sha256sum >/dev/null 2>&1; then
    (cd "${BACKUP_DIR}" && sha256sum "$(basename "${ARCHIVE}")" > "$(basename "${ARCHIVE}").sha256")
    log "  Checksum    : ${ARCHIVE}.sha256"
elif command -v shasum >/dev/null 2>&1; then
    (cd "${BACKUP_DIR}" && shasum -a 256 "$(basename "${ARCHIVE}")" > "$(basename "${ARCHIVE}").sha256")
    log "  Checksum    : ${ARCHIVE}.sha256"
else
    log "  Checksum    : skipped (no sha256sum/shasum available)"
fi

log "Backup OK - ${FILE_COUNT} entries, ${SIZE}"

# ------------------------------------------------------------- rotation ------
if [ "${KEEP}" -gt 0 ] 2>/dev/null; then
    # List matching archives newest first, drop the newest $KEEP, delete the rest.
    OLD_ARCHIVES="$(find "${BACKUP_DIR}" -maxdepth 1 -type f -name "${NAME}_*.tar.gz" -printf '%T@ %p\n' 2>/dev/null \
        | sort -rn \
        | awk -v keep="${KEEP}" 'NR > keep { $1=""; sub(/^ /,""); print }')"

    if [ -n "${OLD_ARCHIVES}" ]; then
        while IFS= read -r old; do
            [ -n "${old}" ] || continue
            rm -f "${old}" "${old}.sha256"
            log "  Rotated out : $(basename "${old}")"
        done <<< "${OLD_ARCHIVES}"
    fi
else
    log "  Rotation    : disabled (KEEP=${KEEP})"
fi

log "Finished successfully"
exit 0
