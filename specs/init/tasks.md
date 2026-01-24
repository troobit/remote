---
references:
    - requirements.md
---
# macOS Remote SSH Access

## Design Constraints

- [x] 1. Document cost-free constraint

- [x] 2. Document SSH-first approach

- [x] 3. Document local console trust assumption

- [x] 4. Document certificate-based auth as baseline

- [x] 5. Document YubiKey/FIDO2 as optional enhancement

## Base SSH Infrastructure

- [x] 6. Install Homebrew OpenSSH with FIDO2 support

- [x] 7. Prioritise Homebrew OpenSSH in PATH

- [x] 8. Enable Remote Login (SSHD)

- [x] 9. Configure macOS firewall for SSH

- [x] 10. Install FIDO2 dependencies (libfido2)

## Certificate-Based SSH Authentication

- [x] 11. Generate ed25519 SSH keypair with strong passphrase

- [x] 12. Install public key on target Mac

- [x] 13. Set correct permissions (~/.ssh 700, authorized_keys 600)

## YubiKey FIDO2 Authentication (Optional)

- [x] 14. Verify YubiKey 5 series compatibility

- [x] 15. Set FIDO2 PIN via YubiKey Manager

- [x] 16. Generate primary FIDO2 SSH key (resident, verify-required)

- [x] 17. Generate backup FIDO2 key on separate device

- [x] 18. Install FIDO2 public keys in authorized_keys

## SSH Server Hardening

- [x] 19. Backup sshd_config with timestamp

- [x] 20. Disable password authentication

- [x] 21. Enable public key authentication only

- [x] 22. Disable root SSH login

- [x] 23. Restrict SSH to explicit users

- [x] 24. Disable agent forwarding

- [x] 25. Configure connection limits (MaxAuthTries, LoginGraceTime, ClientAliveInterval)

- [x] 26. Validate and restart SSH daemon

## Remote Access Configuration

- [x] 27. Select remote access method (direct or tunnel-based)

- [x] 28. Configure tunnel if used (SSH bound to localhost)

- [x] 29. Enforce TLS (Cloudflare auto or Let's Encrypt)

## Mobile Access

- [x] 30. Install iOS SSH client (Termius or equivalent)

- [x] 31. Import certificate-based SSH key to device

- [x] 32. Enable YubiKey via NFC for resident key usage

## Shell Environment

- [x] 33. Confirm zsh as login shell

- [x] 34. Configure minimal shell environment

- [x] 35. Configure terminal capabilities (resize, colour, editor)

## Logging and Maintenance

- [ ] 36. Enable SSH logging (LogLevel VERBOSE)

- [ ] 37. Document log locations

- [ ] 38. Enable macOS automatic security updates

## Documentation

- [ ] 39. Create primary setup documentation

- [ ] 40. Create security model documentation

- [ ] 41. Create operational notes (key rotation, new devices, decommissioning)
