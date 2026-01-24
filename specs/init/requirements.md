# Development Plan: macOS Remote SSH Access Tool

**Last Updated:** 23 January 2026
**Status:** In Planning
**Target:** Intel Mac Configuration with YubiKey FIDO2 Authentication

---

## Project Overview

Build a complete remote access solution for macOS using YubiKey hardware authentication. Features:
- SSH access secured exclusively with YubiKey FIDO2/ed25519-sk keys
- Mobile access via Termius (or other free app, Android options) with YubiKey NFC
- Full zsh/Oh My Zsh environment over SSH

**Out of Scope:** Dynamic DNS setup

---

## Phase 1: Infrastructure & Environment Setup

### ✅ 1.1 Install Homebrew OpenSSH with FIDO2 Support

**Why:** macOS bundles OpenSSH with FIDO2 disabled. Need v8.2+.

```bash
brew install openssh libfido2
```

**Verification:**
```bash
which ssh
ssh -V
```

---

### ✅ 1.2 Configure PATH for Intel Chip

**Target:** Intel Mac using `/usr/local/bin` path

Add to `~/.zshrc`:

```bash
export PATH=/usr/local/bin:$PATH
```

Then reload shell:

```bash
source ~/.zshrc
```

**Verify Homebrew OpenSSH is prioritized:**
```bash
which ssh
```

Should output: `/usr/local/bin/ssh`

---

### ✅ 1.3 Enable Remote Login in System Settings

**Manual Steps:**
1. Open System Settings
2. Navigate to **General** > **Sharing**
3. Enable **Remote Login**
4. Restrict to specific users only (not "All users")
5. Note the computer name for local network access

---

### ✅ 1.4 Configure macOS Firewall for SSH

**Manual Steps:**
1. System Settings > **Network** > **Firewall**
2. Verify SSH (port 22) is allowed through firewall
3. Consider using non-standard port (e.g., 2222) for reduced attack surface

---

## Phase 2: YubiKey FIDO2 Setup

### ✅ 2.1 Verify YubiKey 5 Series Hardware

**Requirements:**
- YubiKey 5 Series or newer (YubiKey 4 does NOT support FIDO2)
- YubiKey 5C NFC recommended for mobile support

**Check connected devices:**
```bash
fido2-token -L
```

---

### ✅ 2.2 Install YubiKey Manager

```bash
brew install --cask yubico-yubikey-manager
```

---

### ✅ 2.3 Set FIDO2 PIN on Primary YubiKey

**Using YubiKey Manager GUI:**
1. Insert YubiKey
2. Open YubiKey Manager
3. Navigate to Interfaces
4. Set a strong PIN (up to 63 characters, can be full passphrase)

**Important:** PIN is the only defense against a stolen key—make it strong.

---

### ✅ 2.4 Generate Primary ed25519-sk SSH Key (Resident)

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -C 'ronan@mac-remote'
```

**Options explained:**
- `resident`: Stores key on YubiKey for portability across machines
- `verify-required`: Enforces PIN on each SSH use
- `-C 'ronan@mac-remote'`: Comment for key identification

---

### 📋 2.5 Generate Backup ed25519-sk SSH Key

**On secondary YubiKey:**

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -O application=ssh:backup -C 'ronan@mac-remote-backup'
```

**Why separate backup:**
- `-O application=ssh:backup` differentiates from primary key
- Store backup YubiKey in secure, separate location
- Both keys should be registered in authorized_keys

---

### 📋 2.6 Configure SSH Agent to Load YubiKey Keys

**Option 1: Load resident keys into agent**
```bash
ssh-add -K
```

**Option 2: Export key handles to ~/.ssh/**
```bash
ssh-keygen -K
```

Add to `~/.zshrc` for automatic loading:
```bash
ssh-add -K 2>/dev/null
```

---

### 📋 2.7 Add Public Keys to ~/.ssh/authorized_keys

**On the target Mac:**

```bash
# Create .ssh directory if needed
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Copy public key content
# ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF... ronan@mac-remote

# Add to authorized_keys
cat >> ~/.ssh/authorized_keys << 'EOF'
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF... ronan@mac-remote
ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF... ronan@mac-remote-backup
EOF

# Set correct permissions
chmod 600 ~/.ssh/authorized_keys
```

---

### 📋 2.8 Test YubiKey SSH Authentication

**Local network test:**
```bash
ssh ronan@localhost
```

**Expected behavior:**
- Prompts for YubiKey touch
- Prompts for PIN (if verify-required set)
- Grants access on success

**Test both YubiKeys** to verify backup works.

---

## Phase 3: SSH Server Hardening

### 📋 3.1 Backup Existing sshd_config

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)

# Verify backup
ls -la /etc/ssh/sshd_config.backup*
```

---

### 📋 3.2 Harden sshd_config - Edit with sudo

**Open in editor:**
```bash
sudo nano /etc/ssh/sshd_config
```

**Apply these settings:**

NOTE THIS MAY REQUIRE ADJUSTMENT, as IT DOESN'T match current use. Use MCP services to validate.

```
# Disable password authentication
PasswordAuthentication no

# Disable keyboard-interactive auth (PAM-based passwords)
KbdInteractiveAuthentication no

# Disable challenge-response
ChallengeResponseAuthentication no

# Require FIDO2 user verification
PubkeyAuthOptions verify-required

# Disable root login
PermitRootLogin no

# Allow only your user
AllowUsers ronan

# Disable agent forwarding
AllowAgentForwarding no
```

---

### 📋 3.3 Restart SSH Daemon

```bash
sudo launchctl stop com.openssh.sshd
sudo launchctl start com.openssh.sshd
```

**Verify SSH is running:**
```bash
sudo launchctl list | grep sshd
```

---

## Phase 4: Remote Access Methods

### 📋 4.1 Network Port Configuration

**For LAN access only (no port forwarding):**
- SSH available only from local network
- No external IP exposure

**For remote access (requires router config):**
1. Access router admin panel
2. Configure port forwarding (port 22 or custom, e.g., 2222)
3. Forward to Mac's local IP on port 22
4. Document external hostname/IP for reference

---

### 📋 4.2 Browser-Based Terminal Access (Optional)

**Option A: Cloudflare Zero Trust (recommended)**
- Requires Cloudflare account
- No public IP exposure
- Zero Trust SSH tunnel setup

**Option B: Self-hosted WebSSH**
- Deploy WebSSH server alongside SSH
- Examples: https://github.com/billchurch/webssh, paramiko-based solutions

---

### 📋 4.3 Mobile Access via Termius

**Setup:**
1. Install Termius app on iPhone/iPad
2. Add SSH host with YubiKey NFC authentication
3. Configure NFC-enabled YubiKey 5C
4. Test YubiKey touch via Termius app

---

### 📋 4.4 Shell Environment Configuration

**Ensure ~/.zshrc has:**
```bash
# Homebrew PATH (Intel)
export PATH=/usr/local/bin:$PATH

# Oh My Zsh configuration
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"  # Or your preferred theme

# SSH agent auto-load
ssh-add -K 2>/dev/null

# Additional aliases/functions as needed
```

**Install Oh My Zsh if needed:**
```bash
sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
```

---

## Phase 5: Documentation & Testing

### 📋 5.1 Create Setup Runbook

Document:
- Prerequisites checklist
- Step-by-step installation order
- Troubleshooting guide
- Backup/recovery procedures

---

### 📋 5.2 Create Connection Instructions

For each access method:
- Mobile (Termius)
- Native SSH client

---

---

## Success Criteria

✅ **All criteria met when:**
1. SSH access available only with YubiKey authentication
2. PIN required on each connection (verify-required working)
3. Full shell environment
4. Documentation complete and tested

---

## Design Constraints

### Cost-Free Constraint
This project prioritizes solutions that incur no ongoing costs. All components use:
- Built-in macOS capabilities (Remote Login, firewall)
- Open-source software (Homebrew OpenSSH, libfido2)
- Free-tier services where external services are needed (e.g., Cloudflare Zero Trust free tier)

Paid alternatives may offer convenience but are not required for full functionality.

### SSH-First Approach
SSH is the foundational protocol for all remote access. This means:
- All remote connections route through SSH (port 22 or custom port)
- No proprietary remote desktop protocols (VNC, RDP) as primary access
- Browser and mobile access achieved via SSH tunnels or SSH-compatible clients
- SSH provides the security boundary for all remote operations

### Local Console Trust Assumption
Physical access to the Mac console is considered trusted. This assumption enables:
- Initial setup and key generation from local terminal
- Recovery procedures that require physical presence
- System administration tasks that bypass network authentication
- The security model focuses on protecting remote access, not local access

### Certificate-Based Authentication as Baseline
Standard SSH key authentication (ed25519) with passphrase protection is the baseline security level:
- Works with any SSH client without special hardware
- Passphrase-protected private keys stored in ~/.ssh/
- Public keys installed in ~/.ssh/authorized_keys
- macOS Keychain can cache passphrases for convenience
- Sufficient for most use cases; hardware tokens enhance but don't replace this

### YubiKey/FIDO2 as Optional Enhancement
Hardware security keys (YubiKey 5 series with FIDO2) provide enhanced authentication:
- **Optional** – Not required for basic SSH access
- Adds hardware-bound authentication (ed25519-sk keys)
- Requires physical touch for each connection
- PIN verification adds second factor
- Resident keys enable portability across machines
- Recommended for high-security requirements or when accessing from untrusted devices

## Notes & Constraints

- **Intel Mac only** – Uses `/usr/local/bin` path
- **No Dynamic DNS** – ISP changes IP too frequently; use manual IP tracking or Cloudflare Zero Trust
- **Network-dependent** – Local network or router port forwarding required for external access
- **YubiKey 5+ only** – YubiKey 4 series does not support FIDO2 SSH
- **Backup critical** – Always maintain secondary YubiKey for access recovery

---

## References

- https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html
- https://github.com/drduh/YubiKey-Guide
- https://termius.com/blog/using-fido2-with-ssh
- https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/use-cases/ssh/

## Original Requirements (Reference)

- Simple remote tool to connect to macOS via SSH
- Authenticate with YubiKey only (no password fallback)
- Remote access via Cloudflare Zero Trust tunnel (DDNS out of scope due to frequent IP changes)
- Full screen shell access with sudo privileges (root login disabled for security)
- Phone access (Termius) and browser access (Cloudflare Zero Trust or WebSSH)
- Default to /Users/ronan with full .zshrc and Oh My Zsh configuration
- YubiKey security documented in local file
- macOS Keychain integration for credential storage
