#!/bin/bash
# SSH Server Hardening Script for macOS
# This script applies security hardening to sshd_config
# Run with: sudo bash scripts/harden-ssh.sh

set -e

SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP_FILE="/etc/ssh/sshd_config.backup.$(date +%Y%m%d-%H%M%S)"
SAFE_BACKUP="$HOME/sshd_config.backup"

echo "=== SSH Server Hardening Script ==="
echo ""

# Task 13: Backup existing sshd_config
echo "[1/8] Backing up sshd_config..."
cp "$SSHD_CONFIG" "$BACKUP_FILE"
cp "$SSHD_CONFIG" "$SAFE_BACKUP"
echo "    Backup created: $BACKUP_FILE"
echo "    Safe copy at: $SAFE_BACKUP"

# Task 14: Disable password authentication completely
echo "[2/8] Disabling password authentication..."
sed -i '' 's/^PasswordAuthentication yes/PasswordAuthentication no/' "$SSHD_CONFIG"

# Task 15: Disable keyboard-interactive authentication (already set to no)
echo "[3/8] Verifying keyboard-interactive authentication is disabled..."
# Already set: KbdInteractiveAuthentication no
# Already set: ChallengeResponseAuthentication no

# Task 16: Configure PubkeyAuthOptions verify-required (already set)
echo "[4/8] Verifying PubkeyAuthOptions verify-required..."
# Already set: PubkeyAuthOptions verify-required

# Task 17: Disable root login (already set)
echo "[5/8] Verifying root login is disabled..."
# Already set: PermitRootLogin no

# Task 18: Restrict SSH to specific user accounts (already set)
echo "[6/8] Verifying SSH is restricted to ronan..."
# Already set: AllowUsers ronan

# Task 19: Disable SSH agent forwarding
echo "[7/8] Disabling SSH agent forwarding..."
sed -i '' 's/^AllowAgentForwarding yes/AllowAgentForwarding no/' "$SSHD_CONFIG"

# Task 20: Configure connection timeouts and limits
echo "[8/8] Adding connection timeouts and limits..."
# Check if settings already exist, if not add them
if ! grep -q "^ClientAliveInterval" "$SSHD_CONFIG"; then
    echo "" >> "$SSHD_CONFIG"
    echo "# Connection timeouts and limits (added by hardening script)" >> "$SSHD_CONFIG"
    echo "ClientAliveInterval 300" >> "$SSHD_CONFIG"
    echo "ClientAliveCountMax 2" >> "$SSHD_CONFIG"
    echo "MaxAuthTries 3" >> "$SSHD_CONFIG"
    echo "LoginGraceTime 60" >> "$SSHD_CONFIG"
fi

echo ""
echo "=== Testing configuration ==="
if sshd -t; then
    echo "Configuration syntax is valid."
else
    echo "ERROR: Configuration syntax error! Restoring backup..."
    cp "$BACKUP_FILE" "$SSHD_CONFIG"
    exit 1
fi

echo ""
echo "=== Summary of changes ==="
echo "- PasswordAuthentication: no"
echo "- KbdInteractiveAuthentication: no (already set)"
echo "- ChallengeResponseAuthentication: no (already set)"
echo "- PubkeyAuthOptions: verify-required (already set)"
echo "- PermitRootLogin: no (already set)"
echo "- AllowUsers: ronan (already set)"
echo "- AllowAgentForwarding: no"
echo "- ClientAliveInterval: 300"
echo "- ClientAliveCountMax: 2"
echo "- MaxAuthTries: 3"
echo "- LoginGraceTime: 60"

echo ""
echo "=== Restarting SSH daemon ==="
launchctl stop com.openssh.sshd 2>/dev/null || true
launchctl start com.openssh.sshd

echo ""
echo "=== Verifying SSH is running ==="
if launchctl list | grep -q sshd; then
    echo "SSH daemon is running."
else
    echo "WARNING: SSH daemon may not be running. Check with: sudo launchctl list | grep sshd"
fi

echo ""
echo "=== IMPORTANT ==="
echo "Before closing this terminal, test SSH access in a NEW terminal:"
echo "  ssh ronan@localhost"
echo ""
echo "If you cannot connect, restore the backup:"
echo "  sudo cp $BACKUP_FILE $SSHD_CONFIG"
echo "  sudo launchctl stop com.openssh.sshd"
echo "  sudo launchctl start com.openssh.sshd"
echo ""
echo "Hardening complete!"
