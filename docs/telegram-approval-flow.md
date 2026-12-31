# Homelab — Telegram Approval Flow (n8n + Cloudflare Zero Trust)

Human-in-the-loop approval pattern using Telegram (`Dock Notifier` bot) and n8n behind Cloudflare Zero Trust.

## Architecture

1. **Manual Trigger** *(placeholder — swap for Schedule, Webhook, or Execute Workflow Trigger in production)*
2. **Ask for Approval (Telegram)** — `Send and wait for response`
   - **Response Type:** `Approval`
   - **Type of Approval:** `Approve and Disapprove`
   - **Approve Within Chat:** `Off` *(uses browser confirmation links to avoid webhook conflicts)*
   - **Chat ID:** `<TELEGRAM_CHAT_ID>` *(digits only)*
   - **Options → Append n8n Attribution:** `Off` *(optional)*
3. **Approved?** (`If` node)
   - Condition: `{{ $json.data.approved }}` is `true`
4. **Reply: Approved** (`true` branch) — Sends confirmation message (`Approved — running task now.`) before/after the target task node.
5. **Reply: Declined** (`false` branch) — Sends cancellation message (`Task declined — cancelled.`).

## Cloudflare Zero Trust Configuration

The main n8n editor (`https://<N8N_DOMAIN>`) remains protected by Cloudflare Access. To allow approval links to resume paused workflows without hitting the login screen, add a public path override:

- **Bypass / Public Path:** `/webhook-waiting/*`

## Key Gotchas & Troubleshooting

- **Why `Approve Within Chat` is Off:** Each Telegram bot only supports one active webhook URL. Because `Telegram — Dock Notifier (Two-Way Relay)` uses that webhook slot (and Manual-Trigger-only workflows cannot be published/activated in newer n8n versions), enabling `Approve Within Chat` causes button taps to spin and hang. Leaving it **Off** generates direct `/webhook-waiting/...` web links that bypass Telegram's `callback_query` webhook and resolve reliably in 1–2 seconds.
- **Browser popup behavior:** Opening a confirmation tab (`Got it, thanks — This page can be closed now`) after tapping **Approve** or **Decline** is expected when `Approve Within Chat` is disabled.
- **`Bad request - please check your parameters`:** Ensure the **Chat ID** field contains only numeric digits with no extra words (e.g., no `chat id` prefix) or spaces.
- **Removing the `Publish` grayed-out state:** n8n auto-saves drafts, and `Publish` stays disabled until the Manual Trigger is replaced with a production trigger.
