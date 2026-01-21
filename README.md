# Remote macOS SSH Access

Secure remote access to your Mac using YubiKey FIDO2 authentication with browser and mobile support.

## Overview

This project provides a complete setup guide for accessing your macOS machine remotely via SSH, secured exclusively with YubiKey hardware authentication. No passwords—physical key presence required for every connection.

**What you get:**
- SSH access from anywhere using YubiKey FIDO2/ed25519-sk keys
- Dynamic DNS for consistent hostname regardless of IP changes
- Browser-based terminal access via Cloudflare Zero Trust or self-hosted WebSSH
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

## Dynamic DNS Setup

For remote access outside your local network, configure Dynamic DNS:

1. Register with [DuckDNS](https://www.duckdns.org) (free, privacy-focused)
2. Create an update script at `~/bin/update-ddns.sh`
3. Schedule via launchd to run every 5 minutes
4. Configure router port forwarding (port 22 or custom)

## Access Methods

| Method | Client | YubiKey Support |
|--------|--------|-----------------|
| Desktop SSH | Terminal | USB direct |
| Mobile SSH | Termius | NFC tap |
| Browser | Cloudflare Zero Trust | WebAuthn |

## Project Structure

```
specs/
└── init/
    ├── requirements.md    # Project requirements
    └── tasks.md           # Implementation checklist with references
```

## References

- [Securing SSH with FIDO2](https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html) - Yubico official guide
- [YubiKey Guide](https://github.com/drduh/YubiKey-Guide) - Comprehensive setup reference
- [DuckDNS](https://www.duckdns.org/spec.jsp) - Free dynamic DNS service
- [Termius FIDO2 Support](https://termius.com/blog/using-fido2-with-ssh) - Mobile SSH client
- [Cloudflare SSH Tunnels](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/use-cases/ssh/) - Browser-based access

## Security Notes

> [!IMPORTANT]
> - Store your backup YubiKey in a physically separate location
> - The FIDO2 PIN is your only defense against a stolen key—use a strong passphrase
> - Test authentication failure without YubiKey to confirm password auth is disabled
