# Remote macOS SSH Access

Secure remote access to your Mac using YubiKey FIDO2 authentication with browser and mobile support.

## Overview

This project provides a complete setup guide for accessing your macOS machine remotely via SSH, secured exclusively with YubiKey hardware authentication. No passwords—physical key presence required for every connection.

**What you get:**
- SSH access from anywhere using YubiKey FIDO2/ed25519-sk keys
- Browser-based terminal access via Cloudflare Zero Trust (recommended for dynamic IPs)
- Mobile access using Termius with YubiKey NFC
- Full zsh/Oh My Zsh shell environment over SSH

## Prerequisites

- **Mac** running macOS Catalina or later
- **YubiKey 5 Series** (5C NFC recommended for mobile support)
- **Backup YubiKey** for recovery scenarios
- **Router access** for port forwarding configuration

## Quick Start

### 1. Install FIDO2-enabled OpenSSH

macOS bundles OpenSSH with FIDO2 disabled. Install the full version via Homebrew:

```bash
brew install openssh libfido2
```

Add to your `~/.zshrc` to prioritize Homebrew SSH:

```bash
export PATH=/opt/homebrew/bin:$PATH  # Apple Silicon
# or /usr/local/bin:$PATH for Intel
```

Verify the installation:

```bash
which ssh    # Should show /opt/homebrew/bin/ssh
ssh -V       # Should show 8.2+
```

### 2. Generate YubiKey SSH Key

Set a FIDO2 PIN on your YubiKey using YubiKey Manager:

```bash
brew install --cask yubico-yubikey-manager
```

Generate a resident ed25519-sk key with PIN verification:

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -C 'your-identifier'
```

> [!NOTE]
> Use `-O application=ssh:backup` when generating your backup YubiKey's key to differentiate it.

### 3. Enable Remote Login

1. Open **System Settings** > **General** > **Sharing**
2. Enable **Remote Login**
3. Restrict access to specific users only

### 4. Harden SSH Server

Edit `/etc/ssh/sshd_config` (backup first!):

```
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no
PubkeyAuthOptions verify-required
PermitRootLogin no
AllowUsers your-username
AllowAgentForwarding no
```

Restart the SSH daemon:

```bash
sudo launchctl stop com.openssh.sshd && sudo launchctl start com.openssh.sshd
```

## Remote Access Options

For remote access outside your local network:

**Option A: Direct Port Forwarding** (requires static or manually tracked IP)
- Configure router port forwarding (port 22 or custom port 2222)
- See `docs/router-port-forwarding.md` for detailed steps

**Option B: Cloudflare Zero Trust Tunnel** (recommended for dynamic IPs)
- No port forwarding required
- Automatic HTTPS
- Works with YubiKey via WebAuthn
- See `docs/web-terminal-evaluation.md` for setup

> **Note:** Dynamic DNS is out of scope for this project due to frequent ISP IP changes.

## Access Methods

| Method | Client | YubiKey Support |
|--------|--------|-----------------|
| Desktop SSH | Terminal | USB direct |
| Mobile SSH | Termius | NFC tap |
| Browser | Cloudflare Zero Trust | WebAuthn |

## Documentation

| Document | Description |
|----------|-------------|
| [Setup Guide](docs/setup-guide.md) | Step-by-step installation and configuration |
| [Security Model](docs/security-model.md) | Threat model and security architecture |
| [Operational Notes](docs/operational-notes.md) | Key rotation, device management, troubleshooting |
| [Mobile Access](docs/mobile-access.md) | iOS/Termius with YubiKey NFC |
| [SSH Logging](docs/ssh-logging.md) | Log locations and monitoring |
| [Router Port Forwarding](docs/router-port-forwarding.md) | External access configuration |
| [Web Terminal Evaluation](docs/web-terminal-evaluation.md) | Cloudflare Zero Trust setup |

## Project Structure

```
docs/                      # Complete documentation
scripts/                   # Hardening and setup scripts
specs/init/
    ├── requirements.md    # Project requirements
    └── tasks.md           # Implementation checklist
```

## References

- [Securing SSH with FIDO2](https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html) - Yubico official guide
- [YubiKey Guide](https://github.com/drduh/YubiKey-Guide) - Comprehensive setup reference
- [Termius FIDO2 Support](https://termius.com/blog/using-fido2-with-ssh) - Mobile SSH client
- [Cloudflare SSH Tunnels](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/use-cases/ssh/) - Browser-based access

## Security Notes

> [!IMPORTANT]
> - Store your backup YubiKey in a physically separate location
> - The FIDO2 PIN is your only defense against a stolen key—use a strong passphrase
> - Test authentication failure without YubiKey to confirm password auth is disabled
