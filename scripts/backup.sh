#!/usr/bin/env bash
# backup.sh - Create a timestamped backup of the site folder and keep only the last 3.
# Backups are saved in ~/backups by default. Override with BACKUP_DIR if needed.

set -u

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
SITE_DIR="$PROJECT_DIR/site"
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
BACKUP_FILE="$BACKUP_DIR/site-backup-$TIMESTAMP.tar.gz"

# Check inputs before doing any work.
if [ ! -d "$SITE_DIR" ]; then
  echo "Error: site folder not found: $SITE_DIR" >&2
  exit 1
fi

mkdir -p "$BACKUP_DIR" || {
  echo "Error: could not create backup folder: $BACKUP_DIR" >&2
  exit 1
}

if ! tar -czf "$BACKUP_FILE" -C "$PROJECT_DIR" site; then
  echo "Error: backup failed." >&2
  exit 1
fi

if [ ! -s "$BACKUP_FILE" ]; then
  echo "Error: backup file is missing or empty: $BACKUP_FILE" >&2
  exit 1
fi

echo "Backup created: $BACKUP_FILE"

# Keep only the newest 3 backups, delete older ones.
ls -t "$BACKUP_DIR"/site-backup-*.tar.gz 2>/dev/null | tail -n +4 | while read -r old_file; do
  rm -f "$old_file"
  echo "Removed old backup: $old_file"
done

exit 0
