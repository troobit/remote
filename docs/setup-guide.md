# macOS Remote SSH Access Setup Guide

Complete setup guide for configuring secure remote SSH access to your Mac with YubiKey FIDO2 authentication.

## Prerequisites

### Hardware
- Mac running macOS Catalina (10.15) or later
- YubiKey 5 series (5C NFC recommended for mobile NFC support)
- Secondary YubiKey for backup access

### Network
- Router access for port forwarding (external access)
- Local network access for initial setup

## Phase 1: Install FIDO2-Enabled OpenSSH

macOS ships with OpenSSH that has FIDO2 support disabled. Install the full version via Homebrew.

### Install Homebrew OpenSSH

```bash
brew install openssh libfido2
```

### Configure PATH

Add to `~/.zshrc`:

```bash
# Intel Mac
export PATH=/usr/local/bin:$PATH

# Apple Silicon Mac
export PATH=/opt/homebrew/bin:$PATH
```

Reload shell:

```bash
source ~/.zshrc
```

### Verify Installation

```bash
which ssh      # Should show Homebrew path, not /usr/bin/ssh
ssh -V         # Should show version 8.2 or later
```

## Phase 2: Enable Remote Login

### System Settings

1. Open **System Settings**
2. Navigate to **General** > **Sharing**
3. Enable **Remote Login**
4. Click the info (i) button next to Remote Login
5. Select **Only these users** and add your user account
6. Note the displayed hostname for local network access

### Verify Firewall

1. System Settings > **Network** > **Firewall**
2. Ensure SSH (port 22) is allowed through firewall
3. If firewall is enabled, click **Options** and verify Remote Login is allowed

## Phase 3: Certificate-Based SSH Authentication

This is the baseline authentication method using standard ed25519 keys.

### Generate SSH Keypair

```bash
ssh-keygen -t ed25519 -C "your-identifier"
```

When prompted:
- Save to default location (`~/.ssh/id_ed25519`)
- Enter a strong passphrase

### Install Public Key

```bash
# Create .ssh directory if needed
mkdir -p ~/.ssh
chmod 700 ~/.ssh

# Add public key to authorized_keys
cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

### Test Certificate Authentication

```bash
ssh localhost
```

You should be prompted for your key passphrase.

## Phase 4: YubiKey FIDO2 Authentication (Optional Enhancement)

### Verify YubiKey Compatibility

```bash
fido2-token -L
```

Should list your YubiKey device.

### Set FIDO2 PIN

1. Install YubiKey Manager: `brew install --cask yubico-yubikey-manager`
2. Open YubiKey Manager
3. Insert YubiKey
4. Navigate to **FIDO2** > **Set PIN**
5. Set a strong PIN (up to 63 characters)

### Generate Primary FIDO2 Key

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -C 'primary-yubikey'
```

Options explained:
- `ed25519-sk`: FIDO2-backed ed25519 key
- `resident`: Stores key on YubiKey for portability
- `verify-required`: Requires PIN on each use

### Generate Backup FIDO2 Key

On your backup YubiKey:

```bash
ssh-keygen -t ed25519-sk -O resident -O verify-required -O application=ssh:backup -C 'backup-yubikey'
```

### Install FIDO2 Public Keys

```bash
cat ~/.ssh/id_ed25519_sk.pub >> ~/.ssh/authorized_keys
```

Repeat for backup key.

### Load Resident Keys into SSH Agent

```bash
ssh-add -K
```

Add to `~/.zshrc` for automatic loading:

```bash
ssh-add -K 2>/dev/null
```

## Phase 5: SSH Server Hardening

### Backup Configuration

```bash
sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)
```

### Create Hardening Configuration

Create `/etc/ssh/sshd_config.d/100-hardening.conf`:

```bash
sudo tee /etc/ssh/sshd_config.d/100-hardening.conf << 'EOF'
# Disable password authentication
PasswordAuthentication no
KbdInteractiveAuthentication no
ChallengeResponseAuthentication no

# Public key authentication
PubkeyAuthentication yes
PubkeyAuthOptions verify-required

# Restrict access
PermitRootLogin no
AllowUsers ronan

# Disable forwarding
AllowAgentForwarding no

# Connection limits
MaxAuthTries 3
LoginGraceTime 60
ClientAliveInterval 300
ClientAliveCountMax 2
EOF
```

### Apply Configuration

```bash
# Validate configuration
sudo sshd -t

# Restart SSH daemon
sudo launchctl stop com.openssh.sshd
sudo launchctl start com.openssh.sshd

# Verify daemon is running
sudo launchctl list | grep sshd
```

### Test Hardened Configuration

1. Open a new terminal window
2. Connect via SSH: `ssh localhost`
3. Verify YubiKey/key authentication works
4. Attempt password login (should fail)

## Phase 6: Remote Access Setup

### Option A: Direct Port Forwarding

For external access via router port forwarding:

1. Set static DHCP reservation for Mac's IP
2. Configure port forwarding on router:
   - External port: 2222 (recommended) or 22
   - Internal IP: Mac's local IP
   - Internal port: 22
   - Protocol: TCP

See [Router Port Forwarding Guide](router-port-forwarding.md) for detailed steps.

### Option B: Cloudflare Zero Trust Tunnel

For dynamic IPs or enhanced security:

1. Create Cloudflare account
2. Install cloudflared: `brew install cloudflared`
3. Authenticate: `cloudflared tunnel login`
4. Create tunnel: `cloudflared tunnel create mac-ssh`
5. Configure tunnel for SSH access

See [Web Terminal Evaluation](web-terminal-evaluation.md) for details.

## Phase 7: Mobile Access

### Install iOS SSH Client

1. Download Termius from App Store
2. Configure Face ID/Touch ID for app access

### Certificate Authentication

1. Generate key on iOS device (recommended) or import existing key
2. Export public key to Mac
3. Add to `~/.ssh/authorized_keys`

### YubiKey NFC Authentication

1. In Termius, go to **Keychain** > **Hardware Key**
2. Tap YubiKey to iPhone's NFC reader (top of device)
3. Enter PIN to register resident key

See [Mobile Access Guide](mobile-access.md) for detailed instructions.

## Verification Checklist

After setup, verify:

- [ ] SSH access works with certificate authentication
- [ ] SSH access works with YubiKey (if configured)
- [ ] Password authentication is disabled
- [ ] Root login is disabled
- [ ] Mobile access works (if configured)
- [ ] External access works (if configured)
- [ ] Backup YubiKey works

## Next Steps

- Review the [Security Model Documentation](security-model.md)
- Set up [SSH Logging](ssh-logging.md) for monitoring
- Document [Operational Procedures](operational-notes.md)

## Quick Reference

| Task | Command |
|------|---------|
| Check SSH version | `ssh -V` |
| List YubiKey resident keys | `ssh-keygen -K` |
| Load keys into agent | `ssh-add -K` |
| Test SSH config | `sudo sshd -t` |
| Restart SSH daemon | `sudo launchctl stop com.openssh.sshd && sudo launchctl start com.openssh.sshd` |
| View SSH logs | `log show --predicate 'process == "sshd"' --last 1h` |
