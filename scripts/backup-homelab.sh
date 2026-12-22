#!/usr/bin/env bash
set -euo pipefail

TIMESTAMP=$(date +%F-%H%M)
BACKUP_ROOT="$HOME/homelab/backups"
BACKUP_DIR="$BACKUP_ROOT/n8n-$TIMESTAMP"
HDD_MOUNT="/mnt/4tb"
HDD_DEST="$HDD_MOUNT/homelab-backups"
GDRIVE_DEST="gdrive:homelab-backups"
LOG_FILE="$HOME/homelab/logs/backup.log"

mkdir -p "$BACKUP_DIR" "$HOME/homelab/logs"

echo "[$(date -Is)] Starting n8n backup -> $BACKUP_DIR" >> "$LOG_FILE"

# 1. Copy compose file and .env
cp -a "$HOME/homelab/compose/docker-compose.yml" "$BACKUP_DIR/"
[ -f "$HOME/homelab/compose/.env" ] && cp -a "$HOME/homelab/compose/.env" "$BACKUP_DIR/"

# 2. Stop n8n briefly for a clean SQLite snapshot
cd "$HOME/homelab/compose"
docker compose stop n8n >> "$LOG_FILE" 2>&1

# 3. Archive bind mounts
tar -czf "$BACKUP_DIR/n8n-data.tar.gz" -C "$HOME/homelab-data/n8n" .
tar -czf "$BACKUP_DIR/n8n-workflows.tar.gz" -C "$HOME/homelab/workflows" .

# 4. Restart n8n immediately
docker compose up -d n8n >> "$LOG_FILE" 2>&1

# 5. Keep only the 14 newest local backup folders on SSD
find "$BACKUP_ROOT" -maxdepth 1 -type d -name 'n8n-*' | sort -r | tail -n +15 | xargs -r rm -rf

# 6. Sync to 4TB external HDD (exFAT-safe flags)
if mountpoint -q "$HDD_MOUNT"; then
  mkdir -p "$HDD_DEST"
  rsync -rltD --delete "$BACKUP_ROOT/" "$HDD_DEST/" >> "$LOG_FILE" 2>&1
else
  echo "[$(date -Is)] WARNING: HDD not mounted at $HDD_MOUNT, skipping rsync." >> "$LOG_FILE"
fi

# 7. Upload to Google Drive via rclone
if command -v rclone >/dev/null 2>&1; then
  rclone copy "$BACKUP_ROOT/" "$GDRIVE_DEST/" >> "$LOG_FILE" 2>&1
fi

echo "[$(date -Is)] Backup complete." >> "$LOG_FILE"
