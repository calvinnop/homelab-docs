# Homelab Documentation & Automation

Documentation, operational runbooks, and backup scripts for a self-hosted 24/7 local AI and automation server built on Ubuntu Linux and Docker.

## Architecture Overview

```text
Gmail Triggers ──▶ n8n (Docker) ──▶ Ollama (qwen2.5:7b) ──▶ ntfy (Mobile Push)
                         │
                         ▼
         Cloudflare Zero Trust Tunnel (icmpyou.fyi)

Daily Backups (cron)
  01:15 AM ──▶ Local snapshot ──▶ 4TB External HDD (/mnt/4tb) ──▶ Google Drive (rclone)
```

## Hardware & Core Stack

* **Host:** GMKtec NucBox M5 Ultra Mini PC (32GB RAM, 1TB SSD, Ubuntu)
* **Storage & Power:** 4TB external HDD, 5TB Google Drive off-site target, UPS with NUT power protection
* **Containers:** Docker & Docker Compose
* **Automation:** n8n (self-hosted, 2FA enabled)
* **Local AI:** Ollama (`qwen2.5:7b`)
* **Networking & Access:** Cloudflare Zero Trust Tunnel (`icmpyou.fyi`), 1Password SSH keys
* **Notifications:** `ntfy` mobile push alerts

## Featured Workflow: Autonomous Flight-Deal Monitor

* Dual Gmail triggers monitor separate inboxes for flight-deal emails.
* Incoming messages are parsed locally by `qwen2.5:7b` via Ollama against structured match rules (origin/destination airport codes, date windows, and USD price limits).
* Matching deals trigger dynamic `ntfy` push notifications labeled by the originating inbox.

## Security & Maintenance Practices

* **Secret & PII Hygiene:** Live `compose/` configs, `.env` files, and API tokens are excluded from version control. Git history is scrubbed with `git-filter-repo`, and commits use a GitHub `noreply` address.
* **Automated Backups:** Daily `cron` jobs snapshot n8n data and mirror backups locally (`rsync`) and off-site (`rclone`).
* **Monthly Maintenance:** OS upgrades, container pulls, and release-note reviews are performed on a scheduled monthly cadence (first weekend of each month) rather than relying on unattended auto-updates.

## Repository Contents

* [`docs/2026-12-22-n8n-backup-and-update.md`](docs/2026-12-22-n8n-backup-and-update.md) — n8n backup, upgrade log, and Flight Deals post-update verification checklist.
* `scripts/backup-homelab.sh` — Automated snapshot, local HDD copy, and `rclone` cloud sync script.

## Changelog

See [CHANGELOG.md](./CHANGELOG.md) for a dated timeline of changes and maintenance checks.

- [Telegram Approval Flow (n8n + Cloudflare Zero Trust)](docs/telegram-approval-flow.md)
