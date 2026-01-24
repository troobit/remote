# Web Terminal Options Evaluation

**Date:** 23 January 2026
**Decision:** Cloudflare Zero Trust (Recommended)

## Options Evaluated

### 1. Cloudflare Zero Trust (Recommended)

**Pros:**
- Free tier includes browser-based SSH terminal
- Automatic HTTPS/TLS - no certificate management required
- Native WebAuthn/FIDO2 support for YubiKey authentication
- No port forwarding required - tunnel bypasses NAT
- Session recording available
- Enterprise-grade security used by Cloudflare internally
- Works with existing YubiKey through GitHub/identity provider MFA

**Cons:**
- Requires Cloudflare account
- Requires domain added to Cloudflare (free)
- Dependency on external service

**Setup Requirements:**
- Cloudflare account (free)
- Domain on Cloudflare (or use `.cfargotunnel.com` subdomain)
- `cloudflared` daemon running on Mac
- Identity provider (GitHub, Google, or One-Time PIN)

### 2. Self-Hosted WebSSH (Python)

**Pros:**
- Fully self-hosted, no external dependencies
- Lightweight Docker deployment
- Simple setup: `docker run -d -p 8888:8888 webssh`

**Cons:**
- Requires manual TLS certificate management (Let's Encrypt)
- No built-in WebAuthn support - needs Authelia or similar reverse proxy
- Requires port forwarding through router
- Must maintain and update Docker container
- Additional complexity for YubiKey web authentication

### 3. Bastillion (Java-based)

**Pros:**
- More features (key management, session auditing)
- Multi-user support

**Cons:**
- Heavier resource usage (Java)
- Complex setup
- Overkill for single-user access
- Same TLS/WebAuthn challenges as WebSSH

### 4. WeTTY / Termix

**Pros:**
- Lightweight alternatives
- Modern interfaces

**Cons:**
- Same challenges: TLS certificates, no WebAuthn
- Port forwarding required

## Decision: Cloudflare Zero Trust

Cloudflare Zero Trust is the clear winner for this project because:

1. **YubiKey Integration**: Cloudflare Access natively supports WebAuthn/FIDO2 through identity providers. Using GitHub as the identity provider, the existing YubiKey can provide phishing-resistant MFA for browser SSH access.

2. **No Port Forwarding**: The tunnel approach means no router configuration changes are needed for web access. The Mac connects outbound to Cloudflare, which handles all inbound connections.

3. **Automatic HTTPS**: Cloudflare provides TLS automatically - no Let's Encrypt setup or certificate renewals to manage.

4. **Security**: Cloudflare uses this exact setup internally with YubiKeys. They prevented a phishing attack in 2022 specifically because of FIDO2 hardware keys with Zero Trust.

5. **Free Tier**: The free tier is sufficient for personal use with browser SSH and basic access policies.

## References

- [How Cloudflare implemented FIDO2 and Zero Trust](https://blog.cloudflare.com/how-cloudflare-implemented-fido2-and-zero-trust/)
- [Cloudflare and Yubico partnership](https://blog.cloudflare.com/making-phishing-defense-seamless-cloudflare-yubico/)
- [Cloudflare WebAuthn support](https://blog.cloudflare.com/cloudflare-now-supports-security-keys-with-web-authentication-webauthn/)
- [Cloudflare Zero Trust SSH documentation](https://developers.cloudflare.com/cloudflare-one/connections/connect-networks/use-cases/ssh/)
