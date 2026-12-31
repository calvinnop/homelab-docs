# Homelab Changelog

### 2026-12-30 — Cloudflare Zero Trust Policy Cleanup

* **Webhook Bypass Removed:** Removed the flagged `/webhook/*` application/bypass policy from the Cloudflare Zero Trust Access dashboard after confirming no active n8n workflows use Webhook triggers.
* **Access Verification:** Confirmed the main n8n web UI remains protected behind the primary Cloudflare Zero Trust Access login policy. If webhook-triggered workflows (e.g., Telegram relay) are added later, a narrowly scoped route with workflow-level authentication will be re-added.

### 2026-12-23 — SSH Access & Automated Backup Verification

* **SSH Authentication:** Configured passwordless SSH access from the laptop to the homelab server using the **1Password SSH Agent** with an Ed25519 key (added to `~/.ssh/authorized_keys` over the local network).
* **Backup Pipeline Verification:** Confirmed the overnight automated backup schedule ran cleanly:
  * **Local Backup:** `backup-homelab.sh` completed on schedule (`01:15`), writing the daily snapshot to the external backup drive.
  * **Cloud Sync:** `rclone` sync to remote cloud storage matched the local snapshot for `n8n-data.tar.gz`, `docker-compose.yml`, and `.env`.
* **Known Minor Item (Deferred):** `n8n-workflows.tar.gz` is currently an empty archive containing only the root directory entry. Full recovery remains covered by `n8n-data.tar.gz`, so standalone workflow JSON export is deferred unless version-controlled workflow diffs are needed later.

## 2026-12-31
- Added [Telegram Approval Flow](docs/telegram-approval-flow.md) documentation (n8n + Cloudflare Zero Trust).
