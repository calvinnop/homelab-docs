# SSH Hardening & 1Password Agent Setup

## Host & Network Summary

* **Hostname:** `homelab`
* **Local IP:** `192.168.12.205` (SSH port `22`)
* **Firewall:** UFW active (`default deny incoming`, allow `OpenSSH` / `22/tcp`)
* **Admin Client:** Windows PC tower (`192.168.12.147`) via non-admin terminal

## Server SSH Configuration (`/etc/ssh/sshd_config.d/01-hardening.conf`)

```text
PubkeyAuthentication yes
PasswordAuthentication no
KbdInteractiveAuthentication no
PermitRootLogin no
PermitEmptyPasswords no
```

## Client Key Management (1Password + Windows Hello)

* **Vault Item:** `Homelab Mini PC` (Ed25519 SSH Key in 1Password)
* **Public Key Fingerprint:** `SHA256:AzWAee6GpWTLQkobftbf+Fnc6NRdJWqnLATkq2koTuM`
* **Authorized Key Path on Host:** `~/.ssh/authorized_keys` (`600`, inside `~/.ssh` `700`)
* **Note:** Run `ssh` from a non-administrator Windows terminal so it communicates with the user-session 1Password SSH agent pipe and triggers Windows authentication.

## Local Recovery Fallback

If SSH access is ever locked out, log in directly on the GMKtec M5 Ultra with a physical monitor and keyboard (`tty2`) to inspect `/etc/ssh/sshd_config.d/01-hardening.conf` or `~/.ssh/authorized_keys`.
