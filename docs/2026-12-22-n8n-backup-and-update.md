# n8n Backup & Update Log (2026-12-22)

## Summary
- **Host:** `homelab` (`~/homelab/compose`)
- **Exposed URL:** `https://n8n.icmpyou.fyi` (Cloudflare Tunnel)
- **Previous Version:** `3.6.4`
- **New Version:** `3.7.4` (pulled via `docker.n8n.io/n8nio/n8n:latest`)
- **Security Change:** Enabled 2FA on owner account (`primary inbox`)

## Backup Steps
1. Created timestamped backup directory under `~/homelab/backups/n8n-YYYY-MM-DD-HHMM`.
2. Copied `docker-compose.yml` and `.env` (preserving `N8N_ENCRYPTION_KEY` / credentials).
3. Stopped `n8n` via `docker compose stop n8n` to avoid mid-write SQLite snapshots.
4. Archived bind mounts:
   - `/home/homelab/homelab-data/n8n` -> `n8n-data.tar.gz` (~1.1 MB)
   - `/home/homelab/homelab/workflows` -> `n8n-workflows.tar.gz` (112 B; workflows stored in SQLite)
5. Restarted stack with `docker compose up -d n8n` and verified archive contents with `ls -la` and `tar -tzf`.

## Update Steps
```bash
cd ~/homelab/compose
docker compose pull n8n
docker compose up -d n8n
docker compose logs -f n8n
```
- `ollama` remained running without interruption.
- Confirmed `n8n` initialized cleanly and UI reported **Version 3.7.4**.

## Post-Update Checks & Follow-Ups
- [x] Enabled 2FA in n8n UI.
- [ ] Verify one scheduled/manual run of the **Flight Deals - LAX to NYC** workflow (`Gmail` -> `Ollama` -> `ntfy`).
- [ ] Copy the backup folder off-SSD to the 4TB external HDD / `rclone` Google Drive backup target.

### Post-Update Follow-Ups (Flight Deals - LAX to NYC)
- **Unified Dual-Gmail Triggers:** Confirmed both `Gmail Trigger - Primary` (`primary inbox`) and `Gmail Trigger - Secondary` (`secondary inbox`) are wired and published.
- **Node Cleanup:** Renamed HTTP nodes to `Ollama - Parse Deal` and `ntfy - Send Alert` (verified `Code in JavaScript` uses `$input.first()`, with no hardcoded node names).
- **Ollama Prompt Tuning (`qwen2.5:7b`):** Added explicit `is_match` rules (LAX → JFK/LGA/EWR, depart 2027-03-15 to 2027-03-31, return ≤ 2027-04-07, USD price; do not fail if `stops`/cabin are missing) and enforced 3-letter `airport_code` output (no `LAX-` prefix).
- **Dynamic Notification Header:** Verified `ntfy` pushes include the triggering inbox label (e.g., `Flight Deal - Secondary (calvin.nop)`) via end-to-end test.
- **Status:** Workflow published and running autonomously; `false` branch left unconnected.
