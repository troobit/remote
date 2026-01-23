---
references:
    - https://developers.yubico.com/SSH/Securing_SSH_with_FIDO2.html
    - https://github.com/drduh/YubiKey-Guide
    - https://termius.com/blog/using-fido2-with-ssh
    - https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/use-cases/ssh/
---
# Remote macOS SSH Access Tool

## Infrastructure Setup

- [x] 1. Install Homebrew OpenSSH with FIDO2 support
  - macOS bundled OpenSSH has FIDO2 disabled via --disable-security-key flag
  - Install via: brew install openssh
  - Requires OpenSSH 8.2+ for FIDO2 (8.3+ recommended for verify-required)

- [x] 2. Configure PATH to prioritize Homebrew OpenSSH
  - Add to ~/.zshrc: export PATH=/opt/homebrew/bin:$PATH (Apple Silicon) or /usr/local/bin (Intel)
  - Verify with: which ssh (should show Homebrew path)
  - Verify version: ssh -V (should show 8.2+)

- [x] 3. Enable Remote Login in macOS System Settings
  - System Settings > General > Sharing > Remote Login
  - Enable for specific users only (not All users)
  - Note the computer name for local network access

- [x] 4. Configure macOS firewall for SSH access
  - System Settings > Network > Firewall
  - Ensure SSH (port 22) is allowed through firewall
  - Consider using non-standard port (e.g. 2222) for reduced attack surface

- [x] 5. Install libfido2 library for hardware key support
  - Install via: brew install libfido2
  - Required for FIDO2 hardware key operations
  - Includes fido2-token utility for key management

## YubiKey FIDO2 Authentication

- [x] 6. Verify YubiKey 5 Series hardware compatibility
  - YubiKey 5 Series or newer required for FIDO2 SSH
  - YubiKey 4 does NOT support FIDO2
  - Use fido2-token -L to list connected devices

- [x] 7. Set FIDO2 PIN on YubiKey using YubiKey Manager
  - Install YubiKey Manager: brew install --cask yubico-yubikey-manager
  - Set strong PIN (can be full passphrase up to 63 characters)
  - PIN is only defense against stolen key - make it strong

- [x] 8. Generate primary ed25519-sk SSH key with resident storage
  - Command: ssh-keygen -t ed25519-sk -O resident -O verify-required -C 'ronan@mac-remote'
  - resident stores key on YubiKey for portability
  - verify-required enforces PIN on each use
  - ed25519-sk preferred over ecdsa-sk for security

- [x] 9. Generate backup ed25519-sk SSH key on secondary YubiKey
  - Use -O application=ssh:backup to differentiate from primary
  - Store backup YubiKey securely in separate location
  - Both keys should be registered in authorized_keys

- [x] 10. Configure SSH agent to load YubiKey keys
  - Use ssh-add -K to load resident keys into agent
  - Or ssh-keygen -K to export key handles to ~/.ssh/
  - Configure in ~/.ssh/config for automatic loading

- [x] 11. Add public keys to ~/.ssh/authorized_keys on target Mac
  - Copy public key content to ~/.ssh/authorized_keys
  - Set permissions: chmod 600 ~/.ssh/authorized_keys
  - Include both primary and backup YubiKey public keys

- [x] 12. Test YubiKey SSH authentication with touch verification
  - Test: ssh ronan@localhost (should prompt for YubiKey touch)
  - Verify PIN prompt appears if verify-required was set
  - Test with both primary and backup YubiKeys

## SSH Server Hardening

- [x] 13. Backup existing sshd_config
  - sudo cp /etc/ssh/sshd_config /etc/ssh/sshd_config.backup
  - Include timestamp in backup filename for reference
  - Store copy in safe location outside /etc/ssh/

- [x] 14. Disable password authentication completely
  - Set PasswordAuthentication no
  - Set ChallengeResponseAuthentication no
  - Ensures ONLY YubiKey auth works - no fallback

- [x] 15. Disable keyboard-interactive authentication
  - Set KbdInteractiveAuthentication no
  - Prevents PAM-based password prompts
  - Required for YubiKey-only enforcement

- [x] 16. Configure PubkeyAuthOptions to require verify-required
  - Set PubkeyAuthOptions verify-required (OpenSSH 8.4+)
  - Forces FIDO2 user verification on server side
  - Double-enforces PIN requirement beyond client config

- [x] 17. Disable root login via SSH
  - Set PermitRootLogin no
  - Root access via sudo after regular user login
  - Reduces attack surface significantly

- [x] 18. Restrict SSH to specific user accounts
  - Set AllowUsers ronan (or specific usernames)
  - Denies all other system users SSH access
  - Consider AllowGroups ssh-users for group-based control

- [x] 19. Disable SSH agent forwarding
  - Set AllowAgentForwarding no
  - Prevents key exposure to remote systems
  - Major security best practice per Yubico guidelines

- [x] 20. Configure connection timeouts and limits
  - Set ClientAliveInterval 300 and ClientAliveCountMax 2
  - Set MaxAuthTries 3 to limit brute force attempts
  - Set LoginGraceTime 60 to limit connection hanging

- [x] 21. Restart SSH daemon and verify configuration
  - sudo launchctl stop com.openssh.sshd
  - sudo launchctl start com.openssh.sshd
  - Test config first: sudo sshd -t

## Remote Access Configuration

- [ ] 22. Configure router port forwarding for SSH (if external access needed)
  - Forward external port (22 or custom) to Mac internal IP
  - Consider using non-standard external port (e.g. 2222)
  - Set static DHCP reservation for Mac to prevent IP changes
  - Note: For frequently changing IPs, use Cloudflare Zero Trust tunnel instead

## Web Browser Terminal Access

- [ ] 23. Evaluate web terminal options (Cloudflare Zero Trust vs self-hosted)
  - Cloudflare Zero Trust: Free tier with browser SSH and session recording
  - Self-hosted WebSSH (Python): Lightweight Docker deployment
  - Bastillion: More features but heavier resource usage

- [ ] 24. Install and configure chosen web terminal solution
  - For Cloudflare: Install cloudflared tunnel on Mac
  - For WebSSH: docker run -d -p 8888:8888 webssh
  - Ensure service auto-starts on boot

- [ ] 25. Configure HTTPS/TLS for web terminal security
  - CRITICAL: Never use HTTP for web terminal - credentials visible
  - Use Let's Encrypt for free TLS certificates
  - Cloudflare provides automatic HTTPS if using their tunnel

- [ ] 26. Integrate YubiKey WebAuthn authentication for web access
  - Cloudflare Zero Trust supports WebAuthn/FIDO2 natively
  - Self-hosted may need reverse proxy with WebAuthn (Authelia)
  - YubiKey provides second factor for web portal access

- [ ] 27. Configure web terminal to connect to local SSH
  - Web terminal connects to localhost:22 or 127.0.0.1
  - User authenticates to web then SSH proxied through
  - Still requires YubiKey for SSH layer authentication

- [ ] 28. Test browser-based terminal access from external network
  - Test from phone browser and desktop browser
  - Verify full-screen terminal works responsively
  - Test session persistence and reconnection

## Mobile Device Access

- [ ] 29. Install Termius iOS app (FIDO2 compatible)
  - Termius is primary iOS SSH client with FIDO2 support
  - Free tier sufficient for basic SSH connections
  - Premium enables sync across devices

- [ ] 30. Configure Termius with YubiKey 5C NFC
  - YubiKey 5C NFC works via NFC on iPhone
  - Place key on top center edge of phone screen
  - May take 2-3 seconds to detect

- [ ] 31. Import SSH key handles to Termius
  - Termius syncs key handles automatically if premium
  - For free tier: manually transfer key handle files
  - Use non-discoverable keys - Termius syncs private key portion

- [ ] 32. Configure host entry for remote Mac
  - Add new host with IP address or Cloudflare tunnel hostname
  - Set port if using non-standard SSH port
  - Associate YubiKey credential with host

- [ ] 33. Test mobile SSH with YubiKey NFC tap
  - Initiate connection and tap YubiKey when prompted
  - Verify PIN entry works on mobile
  - Test both WiFi and cellular connections

- [ ] 34. Configure Termius sync for host persistence
  - Enable Termius vault for encrypted credential sync
  - Sync preserves host configs if phone is replaced
  - Consider iCloud Keychain backup as alternative

## Shell Environment Configuration

- [ ] 35. Configure default shell to zsh
  - macOS default is zsh since Catalina
  - Verify with: echo $SHELL
  - Change if needed: chsh -s /bin/zsh

- [ ] 36. Install and configure Oh My Zsh
  - Install: sh -c "$(curl -fsSL https://raw.github.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
  - Choose theme (robbyrussell default or powerlevel10k)
  - Install useful plugins: git zsh-autosuggestions zsh-syntax-highlighting

- [ ] 37. Set up .zshrc with PATH and environment variables
  - Ensure Homebrew SSH path is prioritized
  - Add aliases for common commands
  - Set EDITOR and other preferred environment vars

- [ ] 38. Configure SSH connection to load user environment
  - SSH sessions should source ~/.zshrc automatically
  - Verify .zprofile and .zshrc are both loaded
  - Test that Oh My Zsh theme renders correctly over SSH

- [ ] 39. Set default working directory to /Users/ronan
  - SSH connections default to user home directory
  - Add cd ~ to .zshrc if needed
  - Verify with: ssh user@host pwd

- [ ] 40. Test full-screen terminal rendering over SSH
  - Test with vim/nano for cursor positioning
  - Verify colors render correctly (256-color support)
  - Test window resizing propagates to remote session

## macOS Keychain Integration

- [ ] 41. Evaluate Keychain integration options for SSH
  - macOS Keychain can store SSH key passphrases
  - Not a replacement for YubiKey - complementary feature
  - Use for encrypting local key handle files

- [ ] 42. Configure SSH to use Keychain for key handle passphrases
  - Add to ~/.ssh/config: UseKeychain yes and AddKeysToAgent yes
  - Stores passphrase for ed25519-sk key handle file
  - Reduces password prompts while maintaining security

- [ ] 43. Store Cloudflare tunnel credentials in Keychain (if using Zero Trust)
  - Use security add-generic-password for CLI storage
  - Or add via Keychain Access.app GUI
  - Reference credentials securely in tunnel configuration

- [ ] 44. Document security credentials storage location
  - Create ~/.ssh/SECURITY.md documenting credential locations
  - List what is in Keychain vs YubiKey vs local files
  - Include recovery procedures for each credential type

## Security Audit and Hardening

- [ ] 45. Verify password authentication is completely disabled
  - Test: ssh -o PubkeyAuthentication=no user@host (should fail immediately)
  - Check sshd_config shows PasswordAuthentication no
  - Verify no PAM bypass exists

- [ ] 46. Test authentication without YubiKey (should fail)
  - Disconnect YubiKey and attempt SSH connection
  - Should receive Permission denied (publickey)
  - Confirms YubiKey is required path

- [ ] 47. Configure fail2ban or similar for brute force protection
  - brew install fail2ban for macOS
  - Configure jail for SSH with appropriate ban times
  - Monitor /var/log/secure for attack patterns

- [ ] 48. Enable SSH logging for audit trail
  - Set LogLevel VERBOSE in sshd_config for detailed logs
  - Logs go to /var/log/system.log on macOS
  - Consider log rotation to prevent disk fill

- [ ] 49. Review and minimize exposed services
  - Run: sudo lsof -i -P | grep LISTEN
  - Disable unnecessary sharing services
  - Only SSH and chosen web terminal should be exposed

- [ ] 50. Configure automatic security updates for macOS
  - System Settings > General > Software Update > Automatic Updates
  - Enable Install Security Responses and system files
  - Consider enabling Automatic macOS Updates

- [ ] 51. Test sudo access after SSH login
  - After SSH login run: sudo -v
  - Should prompt for local user password (not YubiKey)
  - Configure sudoers if passwordless sudo needed

## Documentation and Recovery

- [ ] 52. Document complete setup procedure
  - Write step-by-step guide for recreating this setup
  - Include all configuration file contents
  - Store in version control or secure notes

- [ ] 53. Create YubiKey recovery procedure
  - Document procedure if primary YubiKey is lost
  - Include steps to use backup key and register new primary
  - Note: backup key should already be in authorized_keys

- [ ] 54. Store backup YubiKey in secure location
  - Store in different physical location from primary
  - Consider safe deposit box or trusted family member
  - Record serial number for identification

- [ ] 55. Document emergency local access procedure
  - Physical access to Mac allows login via keyboard/screen
  - Can reset SSH config from local terminal if needed
  - FileVault password required for emergency recovery

- [ ] 56. Test backup YubiKey authentication
  - Use backup YubiKey to SSH into remote Mac
  - Verify all functions work identically
  - Test from both mobile and desktop clients

- [ ] 57. Create troubleshooting guide for common issues
  - Include: YubiKey not detected and Connection refused errors
  - Include: Permission denied and SSH timeout errors
  - Include: Web terminal and mobile app troubleshooting
