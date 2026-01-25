# Operational Notes

Procedures for maintaining, updating, and managing the remote SSH access system.

## Key Rotation

### When to Rotate Keys

- **Immediately**: If key compromise is suspected
- **Recommended**: Every 1-2 years for certificate keys
- **YubiKey**: When hardware is replaced or PIN is compromised

### Rotate Certificate-Based Key

1. Generate new keypair:
   ```bash
   ssh-keygen -t ed25519 -C "new-key-$(date +%Y%m%d)"
   ```

2. Add new public key to authorized_keys:
   ```bash
   cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
   ```

3. Test new key works:
   ```bash
   ssh -i ~/.ssh/id_ed25519 localhost
   ```

4. Remove old public key from authorized_keys:
   ```bash
   # Edit and remove the old key line
   nano ~/.ssh/authorized_keys
   ```

5. Update all clients with new private key

6. Securely delete old private key:
   ```bash
   rm ~/.ssh/id_ed25519.old
   ```

### Rotate YubiKey FIDO2 Key

1. Insert new/rotated YubiKey
2. Set FIDO2 PIN if not already set
3. Generate new key:
   ```bash
   ssh-keygen -t ed25519-sk -O resident -O verify-required -C "yubikey-$(date +%Y%m%d)"
   ```
4. Add to authorized_keys:
   ```bash
   cat ~/.ssh/id_ed25519_sk.pub >> ~/.ssh/authorized_keys
   ```
5. Test authentication
6. Remove old key from authorized_keys
7. Optionally reset old YubiKey's FIDO2 application

## Adding New Devices

### New Desktop/Laptop (Certificate)

1. On new device, generate keypair:
   ```bash
   ssh-keygen -t ed25519 -C "device-name-$(date +%Y%m%d)"
   ```

2. Copy public key to Mac:
   ```bash
   # From new device
   cat ~/.ssh/id_ed25519.pub
   # Copy output
   ```

3. On Mac, add to authorized_keys:
   ```bash
   echo "ssh-ed25519 AAAAC3... device-name" >> ~/.ssh/authorized_keys
   ```

4. Test connection from new device

### New Desktop/Laptop (YubiKey)

1. Insert YubiKey into new device
2. Export resident key handle:
   ```bash
   ssh-keygen -K
   ```
3. Key files created in current directory
4. Test connection - YubiKey tap required

### New iOS Device (Termius)

1. Install Termius on new device
2. In Termius, generate new key or import hardware key
3. Export public key
4. Add public key to Mac's authorized_keys
5. Configure host connection
6. Test connection

See [Mobile Access Guide](mobile-access.md) for detailed steps.

### New YubiKey (Backup)

1. Set FIDO2 PIN on new YubiKey
2. Generate backup key:
   ```bash
   ssh-keygen -t ed25519-sk -O resident -O verify-required -O application=ssh:backup -C 'backup-yubikey-$(date +%Y%m%d)'
   ```
3. Add public key to authorized_keys
4. Test authentication
5. Store backup YubiKey in separate secure location

## Decommissioning

### Remove Device Access

1. Identify the public key for the device in `~/.ssh/authorized_keys`
2. Remove the line from authorized_keys:
   ```bash
   nano ~/.ssh/authorized_keys
   # Delete the line for the device
   ```
3. Verify the device can no longer connect

### Decommission Lost/Stolen YubiKey

1. Immediately remove its public key from authorized_keys
2. Connect using backup YubiKey to make changes
3. Review SSH logs for unauthorized access
4. Consider generating new primary key on replacement YubiKey

### Decommission the Mac SSH Server

1. Remove port forwarding rules from router
2. Disable Cloudflare tunnel if configured
3. Remove Remote Login:
   - System Settings > General > Sharing
   - Disable Remote Login
4. Optionally remove SSH configuration:
   ```bash
   sudo rm /etc/ssh/sshd_config.d/100-hardening.conf
   sudo rm /etc/ssh/sshd_config.d/200-logging.conf
   ```
5. Remove authorized_keys:
   ```bash
   rm ~/.ssh/authorized_keys
   ```

## Troubleshooting

### Cannot Connect

1. Verify SSH daemon is running:
   ```bash
   sudo launchctl list | grep sshd
   ```

2. Verify Remote Login is enabled in System Settings

3. Check SSH configuration:
   ```bash
   sudo sshd -t
   ```

4. Test locally first:
   ```bash
   ssh localhost
   ```

5. Check firewall allows SSH:
   ```bash
   sudo /usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
   ```

### YubiKey Not Detected

1. Check YubiKey is inserted properly
2. Verify FIDO2 support:
   ```bash
   fido2-token -L
   ```

3. Check OpenSSH version supports FIDO2:
   ```bash
   ssh -V   # Needs 8.2+
   which ssh # Should be Homebrew version
   ```

4. Try re-exporting resident key:
   ```bash
   ssh-keygen -K
   ```

### "Permission denied (publickey)"

1. Verify public key is in authorized_keys:
   ```bash
   cat ~/.ssh/authorized_keys
   ```

2. Check file permissions:
   ```bash
   ls -la ~/.ssh/
   # Should be: drwx------ .ssh
   #            -rw------- authorized_keys
   ```

3. Fix permissions if needed:
   ```bash
   chmod 700 ~/.ssh
   chmod 600 ~/.ssh/authorized_keys
   ```

4. Check sshd_config allows your user:
   ```bash
   sudo sshd -T | grep allowusers
   ```

### Connection Timeout (External Access)

1. Verify external IP hasn't changed:
   ```bash
   curl -s ifconfig.me
   ```

2. Check port forwarding on router

3. Test from external network (not local)

4. Check ISP isn't blocking port (try non-standard port)

5. Consider CGNAT - may need Cloudflare tunnel

### YubiKey PIN Locked

After 8 incorrect PIN attempts, the FIDO2 PIN is locked.

**To reset:**
1. Open YubiKey Manager
2. Go to FIDO2 > Reset
3. **Warning**: This deletes all FIDO2 credentials on the key
4. Set new PIN
5. Generate new SSH keys
6. Update authorized_keys

## Maintenance Tasks

### Weekly

- Review SSH logs for anomalies:
  ```bash
  log show --predicate 'process == "sshd" AND eventMessage CONTAINS "Failed"' --last 7d
  ```

### Monthly

- Verify backup YubiKey works:
  ```bash
  # Insert backup YubiKey and test
  ssh localhost
  ```

- Check for OpenSSH updates:
  ```bash
  brew outdated openssh
  ```

### Quarterly

- Audit authorized_keys for unknown keys
- Review sshd_config for drift from baseline
- Test recovery procedure with backup key

### Annually

- Consider key rotation
- Review security model against current threats
- Update documentation

## Emergency Procedures

### Lost All YubiKeys

If all YubiKeys are lost and no certificate backup exists:

1. Access Mac physically (local console is trusted)
2. Add new temporary certificate key:
   ```bash
   ssh-keygen -t ed25519 -C "emergency-recovery"
   cat ~/.ssh/id_ed25519.pub >> ~/.ssh/authorized_keys
   ```
3. Order new YubiKeys
4. Provision new FIDO2 keys
5. Remove temporary certificate key

### Suspected Compromise

1. Physically disconnect Mac from network
2. Review recent SSH logs
3. Check authorized_keys for unknown entries
4. Change all authentication credentials
5. Consider OS reinstall if root compromise suspected

### SSH Daemon Won't Start

1. Check configuration syntax:
   ```bash
   sudo sshd -t
   ```

2. Review recent config changes:
   ```bash
   ls -la /etc/ssh/sshd_config.d/
   ```

3. Temporarily move custom configs:
   ```bash
   sudo mv /etc/ssh/sshd_config.d/*.conf /tmp/
   ```

4. Restart daemon:
   ```bash
   sudo launchctl stop com.openssh.sshd
   sudo launchctl start com.openssh.sshd
   ```

5. Restore configs one by one, testing each

## Configuration Backup

### Backup SSH Configuration

```bash
# Create backup directory
mkdir -p ~/backups/ssh-config

# Backup configuration
sudo cp /etc/ssh/sshd_config ~/backups/ssh-config/
sudo cp -r /etc/ssh/sshd_config.d ~/backups/ssh-config/
cp ~/.ssh/authorized_keys ~/backups/ssh-config/

# Note: Never backup private keys to unencrypted storage
```

### Restore SSH Configuration

```bash
# Restore configuration
sudo cp ~/backups/ssh-config/sshd_config /etc/ssh/
sudo cp -r ~/backups/ssh-config/sshd_config.d/* /etc/ssh/sshd_config.d/
cp ~/backups/ssh-config/authorized_keys ~/.ssh/

# Verify and restart
sudo sshd -t
sudo launchctl stop com.openssh.sshd
sudo launchctl start com.openssh.sshd
```

## Quick Reference

| Task | Command |
|------|---------|
| View SSH logs | `log show --predicate 'process == "sshd"' --last 1h` |
| Test SSH config | `sudo sshd -t` |
| Restart SSH | `sudo launchctl stop com.openssh.sshd && sudo launchctl start com.openssh.sshd` |
| List YubiKey keys | `ssh-keygen -K` |
| Check external IP | `curl -s ifconfig.me` |
| Check SSH version | `ssh -V` |
| View authorized_keys | `cat ~/.ssh/authorized_keys` |
| List FIDO2 devices | `fido2-token -L` |
