# Zero Trust Remote Access Architecture for Self-Hosted n8n

## Overview

To enable secure remote management and external webhook ingestion (e.g., Telegram Bot API) for a self-hosted **n8n** instance without exposing inbound ports on the home router, traffic is routed through an outbound-only **Cloudflare Tunnel (`cloudflared`)** protected by **Cloudflare Zero Trust Access**.

## Architecture & Traffic Flow

```text
[ User Browser ] ──HTTPS──▶ [ Cloudflare Edge + Zero Trust Access (OTP Policy) ]
                                            │
[ Telegram API ] ──HTTPS──▶ [ Cloudflare Edge (Bypass Policy: /webhook/*) ]
                                            │
                             (Outbound QUIC Tunnel / No Open Router Ports)
                                            │
                                            ▼
                             ┌─────────────────────────────────┐
                             │ Docker Bridge Network (ai_net)  │
                             │                                 │
                             │  [ cloudflared ] ─HTTP─▶ [ n8n ]│
                             │                           │     │
                             │                           ▼     │
                             │                       [ ollama ]│
                             └─────────────────────────────────┘
```

## Security Controls Implemented

* **Zero Inbound Attack Surface:** Eliminated port forwarding and public IP exposure by running `cloudflared` inside Docker to establish an outbound-only tunnel.
* **Identity-Aware Access Gate:** Enforced Cloudflare Zero Trust Access (One-Time PIN email authentication) on the root application domain.
* **Scoped Webhook Bypass:** Created a separate path-scoped Zero Trust policy (`n8n.<domain>/webhook/*`) permitting external webhook POST requests without opening the admin UI.
* **Container Network Isolation:** Connected `cloudflared`, `n8n`, and `ollama` over a dedicated Docker bridge network (`ai_net`) so internal services remain isolated from the host LAN.
* **Host Firewall & Secrets Hygiene:** Restricted direct LAN management ports via UFW rules and stored `CLOUDFLARE_TUNNEL_TOKEN` in an untracked `.env` file.

## Reverse Proxy Configuration (`docker-compose.yml`)

Key environment variables required for n8n behind a TLS-terminating tunnel:

```env
N8N_HOST=n8n.<domain>
N8N_PROTOCOL=https
N8N_WEBHOOK_URL=https://n8n.<domain>/
N8N_PROXY_HOPS=1
```
