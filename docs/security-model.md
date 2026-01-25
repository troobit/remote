# Security Model

This document describes the security architecture and threat model for the macOS remote SSH access system.

## Design Principles

### 1. Defense in Depth

Multiple security layers protect remote access:

1. **Network layer**: Firewall, non-standard ports, optional tunnel
2. **Protocol layer**: SSH encryption, key exchange
3. **Authentication layer**: Public key + optional hardware token
4. **Authorization layer**: User allowlist, root login disabled
5. **Audit layer**: Verbose logging, session tracking

### 2. Zero Trust for Remote Access

All remote connections are treated as untrusted:

- No password authentication over the network
- Public key cryptography required
- Hardware token verification available
- Connection limits prevent brute force

### 3. Trusted Local Console

Physical access to the Mac console is considered trusted:

- Local terminal can perform administrative tasks
- Initial setup and key generation happens locally
- Recovery procedures require physical presence

## Authentication Tiers

### Tier 1: Certificate-Based (Baseline)

Standard ed25519 SSH keys with passphrase protection.

**Components:**
- Private key: `~/.ssh/id_ed25519` (encrypted with passphrase)
- Public key: Installed in `~/.ssh/authorized_keys`
- Passphrase: Cached in macOS Keychain

**Security properties:**
- Requires possession of private key file
- Requires knowledge of passphrase
- Vulnerable to: malware exfiltrating key file, keyloggers capturing passphrase

**Suitable for:**
- Low-to-medium risk environments
- Access from trusted personal devices
- Users without hardware tokens

### Tier 2: FIDO2/YubiKey (Enhanced)

Hardware-backed ed25519-sk keys with PIN verification.

**Components:**
- Private key: Stored on YubiKey hardware (non-exportable)
- Public key: Installed in `~/.ssh/authorized_keys`
- PIN: Set on YubiKey FIDO2 application

**Security properties:**
- Requires physical possession of YubiKey
- Requires knowledge of PIN
- Requires physical touch for each authentication
- Private key cannot be extracted from hardware
- Resistant to: malware, keyloggers, phishing

**Suitable for:**
- High-security requirements
- Access from untrusted or shared devices
- Users requiring phishing-resistant authentication

## Threat Model

### In-Scope Threats

| Threat | Mitigation |
|--------|------------|
| Password brute force | Password authentication disabled |
| Key theft via malware | YubiKey stores key in hardware |
| Stolen laptop | Passphrase/PIN required for key use |
| Network eavesdropping | SSH encryption |
| Man-in-the-middle | Host key verification |
| Unauthorized users | AllowUsers directive restricts access |
| Root compromise | PermitRootLogin disabled |
| Automated scanning | MaxAuthTries limits, non-standard ports |
| Session hijacking | Agent forwarding disabled |

### Out-of-Scope Threats

| Threat | Reason |
|--------|--------|
| Physical access to Mac | Local console considered trusted |
| Compromised macOS kernel | Requires OS-level security |
| Hardware implants | Beyond SSH security model |
| Nation-state attackers | Exceeds personal security requirements |
| Denial of service | Network availability not guaranteed |

## SSH Server Hardening

### Authentication Settings

```
PasswordAuthentication no          # No network passwords
KbdInteractiveAuthentication no    # No PAM-based passwords
ChallengeResponseAuthentication no # No challenge-response
PubkeyAuthentication yes           # Public key required
PubkeyAuthOptions verify-required  # FIDO2 user verification
```

### Access Restrictions

```
PermitRootLogin no      # No root access via SSH
AllowUsers ronan        # Explicit user allowlist
AllowAgentForwarding no # Prevent session hijacking
```

### Connection Limits

```
MaxAuthTries 3           # Limit authentication attempts
LoginGraceTime 60        # 60 seconds to authenticate
ClientAliveInterval 300  # 5 minute keepalive
ClientAliveCountMax 2    # Disconnect after 10 min idle
```

### Logging

```
LogLevel VERBOSE         # Detailed authentication logging
```

## Key Management

### Primary Key

- Generated with: `ssh-keygen -t ed25519-sk -O resident -O verify-required`
- Stored on: Primary YubiKey
- PIN protected: Yes
- Touch required: Yes

### Backup Key

- Generated with: `ssh-keygen -t ed25519-sk -O resident -O verify-required -O application=ssh:backup`
- Stored on: Secondary YubiKey
- PIN protected: Yes
- Touch required: Yes
- Physical storage: Separate secure location

### Certificate Key (Optional Baseline)

- Generated with: `ssh-keygen -t ed25519`
- Stored in: `~/.ssh/id_ed25519` (encrypted)
- Passphrase protected: Yes
- Backup: Encrypted copy in secure storage

## Network Security

### Port Configuration

| Configuration | Security Tradeoff |
|--------------|-------------------|
| Port 22 (standard) | Easier to remember, more scanning |
| Port 2222+ (non-standard) | Reduces automated attacks, obscurity only |
| Tunnel only | No direct exposure, depends on tunnel provider |

### Firewall Rules

macOS firewall configured to:
- Allow incoming SSH connections
- Block all other inbound connections
- Allow outbound connections

### External Access Options

1. **Direct port forwarding**: Router forwards external port to Mac
2. **Cloudflare Tunnel**: Outbound-only tunnel, no port forwarding needed
3. **VPN**: Connect to home network first, then SSH internally

## Attack Surface Analysis

### Exposed Services

| Service | Port | Exposure | Risk |
|---------|------|----------|------|
| SSH | 22/2222 | LAN or Internet | Medium |
| All others | - | Blocked | None |

### Authentication Attack Surface

| Vector | Protected By |
|--------|-------------|
| Password guessing | Disabled |
| Key brute force | Computationally infeasible |
| PIN brute force | 8 attempts then lockout |
| Stolen key file | Passphrase required |
| Stolen YubiKey | PIN required |

## Incident Response

### Compromised Password

Not applicable - password authentication disabled.

### Compromised Certificate Key

1. Remove public key from `~/.ssh/authorized_keys`
2. Generate new keypair
3. Install new public key
4. Update all clients

### Lost/Stolen YubiKey

1. Connect using backup YubiKey
2. Remove compromised key from `~/.ssh/authorized_keys`
3. Revoke YubiKey FIDO2 credentials (optional)
4. Provision new YubiKey if needed

### Suspected Server Compromise

1. Disconnect from network
2. Review SSH logs for unauthorized access
3. Check for unauthorized keys in `~/.ssh/authorized_keys`
4. Verify sshd_config integrity
5. Consider OS reinstall for complete compromise

## Compliance Considerations

This configuration aligns with:

- **NIST SP 800-53**: Access Control (AC), Identification and Authentication (IA)
- **CIS macOS Benchmark**: SSH hardening recommendations
- **FIDO2 WebAuthn**: Phishing-resistant authentication standard

## Security Maintenance

### Regular Tasks

- Review SSH logs weekly for anomalies
- Verify authorized_keys contains only expected keys
- Test backup YubiKey quarterly
- Update OpenSSH when security patches released

### Annual Review

- Assess if security model still meets requirements
- Review new authentication technologies
- Update documentation as needed
