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
                         ┌─────────────────────────────────────┐
                         │   Docker Bridge Network (ai_net)    │
                         │                                     │
                         │  [ cloudflared ] ──HTTP──▶ [ n8n ]  │
                         │                               │     │
                         │                               ▼     │
                         │                          [ ollama ] │
                         └─────────────────────────────────────┘



## Security Controls Implemented
Zero Inbound Attack Surface: Eliminated port forwarding and public IP exposure by running cloudflared inside Docker to establish outbound-only QUIC connections to Cloudflare edge nodes.

Identity-Aware Access Gate: Enforced Cloudflare Zero Trust Access (One-Time PIN email authentication) on the root application domain (n8n.<domain>) before requests reach the container.

Scoped Webhook Bypass: Created a separate path-scoped Zero Trust policy (n8n.<domain>/webhook/*) permitting external webhook POST requests while keeping the administrative UI locked behind authentication.

Container Network Isolation: Connected cloudflared, n8n, and ollama over a dedicated Docker bridge network (ai_net) so internal service routing (http://n8n:5678) stays isolated from external interfaces.

Host Firewall & Secrets Hygiene: Restricted direct LAN management ports via UFW rules, stored CLOUDFLARE_TUNNEL_TOKEN in an untracked .env file (chmod 600), and practiced immediate token rotation with replica disconnection.

Reverse Proxy Configuration (docker-compose.yml)
Key environment variables required for n8n behind a TLS-terminating tunnel:

N8N_HOST=n8n.<domain>

N8N_PROTOCOL=https

N8N_WEBHOOK_URL=https://n8n.<domain>/

N8N_PROXY_HOPS=1

---

### 2. Resume & LinkedIn Bullets

**Resume Project Bullets (Cloud Security / DevSecOps / SRE Focus):**
* **Zero Trust Remote Access & AI Workflow Automation (Homelab):** Architected a containerized automation stack (**Docker Compose, n8n, Ollama**) on headless Ubuntu Linux, eliminating inbound router port exposure via an outbound-only **Cloudflare Tunnel (`cloudflared`)** over an isolated Docker bridge network (`ai_net`).
* **Identity & Access Policy Enforcement:** Configured **Cloudflare Zero Trust Access** with identity-based One-Time PIN authentication for administrative UI access alongside path-scoped webhook bypass policies (`/webhook/*`) for secure external API integrations.
* **Defense-in-Depth & Secrets Management:** Hardened host ingress with **UFW** firewall rules, enforced least-privilege permissions (`chmod 600`) on untracked `.env` secrets, and executed Zero Trust tunnel token rotation with active session revocation.

**LinkedIn Project Summary:**
> Built and secured a self-hosted AI automation environment on Ubuntu Linux using Docker Compose, n8n, and local Ollama LLMs. Rather than opening firewall ports or exposing a public IP, I deployed an outbound-only Cloudflare Tunnel (`cloudflared`) over an isolated Docker bridge network and layered Cloudflare Zero Trust Access policies in front of the application—enforcing email OTP authentication for the admin interface while scoping a dedicated bypass rule for external webhook endpoints.

---

### 3. Quick Git Check Before Committing
Before pushing this doc to GitHub from your `homelab` SSH session, verify that `.env` is ignored so your newly rotated token stays strictly local:
```bash
cd ~/homelab
git status
