# Self-Hosted AI Stack (Ollama + n8n)

## Overview
Local LLM inference and workflow orchestration running via Docker Compose on `homelab` (`192.168.12.205`).

- **Orchestration:** n8n Community Edition (Registered) on `http://192.168.12.205:5678`
- **Inference Engine:** Ollama on internal Docker bridge (`http://ollama:11434`)
- **Starter Model:** `qwen2.5:7b`
- **Docker Network:** `ai_net` (bridge)

## Directory & Persistence Layout
- **Compose file:** `~/homelab/compose/docker-compose.yml`
- **Workflow exports:** `~/homelab/workflows/`
- **Ollama models & config:** `/home/homelab/homelab-data/ollama` -> `/root/.ollama`
- **n8n SQLite DB & credentials:** `/home/homelab/homelab-data/n8n` -> `/home/node/.n8n`

## Firewall Access
Port `5678/tcp` is restricted via UFW to the Windows workstation (`192.168.12.147`):
```bash
sudo ufw allow from 192.168.12.147 to any port 5678 proto tcp
## Common Operations
```bash
# Start or update stack
cd ~/homelab/compose && docker compose up -d

# Restart n8n after license or config changes
cd ~/homelab/compose && docker compose restart n8n

# Pull or list local Ollama models
docker exec -it ollama ollama pull qwen2.5:7b
docker exec -it ollama ollama list
