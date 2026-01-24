# Mobile SSH Access Guide

This guide covers setting up mobile SSH access to your Mac using iOS SSH clients with both certificate-based and YubiKey NFC authentication.

## Prerequisites

- SSH server configured and accessible (see router-port-forwarding.md for external access)
- For certificate auth: ed25519 private key with passphrase
- For YubiKey auth: YubiKey 5 series with NFC capability and resident key configured

## iOS SSH Client Options

### Recommended: Termius (Free tier)

**Why Termius:**
- Native FIDO2/YubiKey NFC support
- Free tier supports SSH key authentication
- Secure key storage in iOS Keychain
- Clean, modern interface

**Download:** [App Store - Termius](https://apps.apple.com/app/termius-ssh-client/id549039908)

### Alternative Options

| App | Free | Key Import | YubiKey NFC | Notes |
|-----|------|------------|-------------|-------|
| Termius | Yes | Yes | Yes | Best overall |
| Prompt 3 | No ($24.99) | Yes | Limited | Panic quality |
| Blink Shell | No ($19.99) | Yes | Yes | MOSH support |
| Secure ShellFish | Yes | Yes | No | Good free option |

## Task 30: Install iOS SSH Client

### Installation Steps

1. Open the App Store on your iOS device
2. Search for "Termius"
3. Download and install Termius - SSH Client
4. Launch the app and complete initial setup
5. Create a Termius account (optional, enables sync) or skip for local-only

### Initial Configuration

1. Open Termius > Settings (gear icon)
2. Enable Face ID/Touch ID for app access
3. Set auto-lock timeout (recommended: 5 minutes)

## Task 31: Import Certificate-Based SSH Key

### Method 1: Generate Key on Device (Recommended)

Generate a new key pair directly on the iOS device for better security:

1. In Termius, tap **Keychain** (key icon)
2. Tap **+** > **Generate Key**
3. Configure:
   - **Name**: iPhone-Mac-Access
   - **Type**: ED25519 (recommended) or RSA 4096
   - **Passphrase**: Set a strong passphrase
4. Tap **Save**
5. Tap the key > **Export Public Key**
6. Share the public key to your Mac (AirDrop, email, etc.)

**On the Mac**, add the public key to authorized_keys:

```bash
# Append the iOS device's public key
echo "ssh-ed25519 AAAAC3NzaC1l... iPhone-Mac-Access" >> ~/.ssh/authorized_keys
chmod 600 ~/.ssh/authorized_keys
```

### Method 2: Import Existing Key

If you already have an ed25519 key you want to use:

#### Option A: Via Files App

1. Transfer private key file to iPhone via AirDrop or iCloud Drive
2. In Termius, tap **Keychain** > **+** > **Import from Files**
3. Select the private key file
4. Enter the key passphrase
5. **Delete the key file from Files** after import (security)

#### Option B: Via Clipboard (Less Secure)

1. On Mac, copy private key: `cat ~/.ssh/id_ed25519 | pbcopy`
2. In Termius, tap **Keychain** > **+** > **Paste from Clipboard**
3. Enter passphrase
4. Clear clipboard immediately

### Configure SSH Host

1. In Termius, tap **Hosts** > **+**
2. Configure:
   - **Alias**: Mac Home
   - **Hostname**: Your external IP or `192.168.4.51` for LAN
   - **Port**: 22 (or 2222 if using non-standard port)
   - **Username**: ronan
   - **Key**: Select the imported/generated key
3. Tap **Save**

### Test Connection

1. Tap the host to connect
2. Enter key passphrase when prompted
3. Verify full shell access and environment

## Task 32: Enable YubiKey via NFC for Resident Key Usage

### Requirements

- YubiKey 5 series with NFC (5C NFC, 5 NFC, etc.)
- Resident SSH key already configured on YubiKey
- iOS 13.0 or later

### Verify YubiKey Has Resident Key

On your Mac, verify the resident key exists:

```bash
# List resident keys on YubiKey
ssh-keygen -K
# Should output key files: id_ed25519_sk_rk*
```

### Termius YubiKey NFC Setup

1. In Termius, go to **Keychain**
2. Tap **+** > **Hardware Key**
3. When prompted, hold your YubiKey near the top of your iPhone (NFC antenna location)
4. Enter YubiKey PIN when prompted
5. Termius will detect and register the resident key

### Configure Host for YubiKey

1. Edit your SSH host in Termius
2. Under **Key**, select the hardware key
3. Save the host configuration

### Using YubiKey NFC for Authentication

1. Tap the host to connect
2. When prompted, hold YubiKey to iPhone's NFC reader (top of device)
3. Enter YubiKey PIN if verify-required is set
4. Touch YubiKey again if user presence required
5. Connection established

### NFC Tips

- **Positioning**: NFC antenna is at the top of iPhone. Hold YubiKey flat against the top back of the phone
- **Keep steady**: Hold for 1-2 seconds until iOS confirms read
- **Remove case**: Some thick cases may interfere with NFC
- **Multiple taps**: verify-required keys need PIN entry then a second touch

## Connection Profiles

### LAN Access (Home Network)

```
Host: 192.168.4.51
Port: 22
User: ronan
Key: [Your SSH Key]
```

### External Access (Outside Home)

```
Host: [Your external IP]
Port: 2222 (or 22 if standard port)
User: ronan
Key: [Your SSH Key]
```

### Via Cloudflare Tunnel (If Configured)

```
Host: [your-tunnel.cloudflare-access-domain]
Port: 22
User: ronan
Key: [Your SSH Key]
```

## Troubleshooting

### Connection refused from mobile
- Verify SSH daemon running on Mac
- Check firewall allows SSH
- Confirm correct IP/hostname
- Verify port forwarding if connecting externally

### YubiKey NFC not detected
- Ensure Bluetooth and NFC are enabled in iOS Settings
- Position YubiKey at top of iPhone
- Try removing phone case
- Restart Termius app

### Key authentication fails
- Verify public key is in Mac's authorized_keys
- Check key passphrase is correct
- Ensure key format is supported (ED25519 recommended)
- Check Mac's sshd_config allows PubkeyAuthentication

### "Permission denied (publickey)"
- Public key not in authorized_keys
- Wrong username
- Key file permissions incorrect on Mac (should be 600)
- sshd_config restricting allowed users

### YubiKey PIN failures
- PIN is case-sensitive
- After 8 wrong attempts, FIDO2 PIN is locked
- Use YubiKey Manager to reset PIN (loses all FIDO2 credentials)

## Security Recommendations

1. **Use unique key per device**: Generate separate keys for iPhone, iPad, etc.
2. **Strong passphrases**: Use memorable but complex passphrases
3. **Enable biometric unlock**: Use Face ID/Touch ID in Termius
4. **Auto-lock**: Set short auto-lock timeout
5. **Prefer YubiKey**: Use hardware key when available for strongest security
6. **Remote wipe**: Enable Find My iPhone for remote key deletion if device lost
