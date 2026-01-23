#!/bin/bash
# SSH Server Hardening Script for macOS
# This script applies security hardening to sshd_config for YubiKey-only authentication
#
# Changes applied:
# - Task 14: Disable password authentication (PasswordAuthentication no)
# - Task 15: Disable keyboard-interactive authentication (already done)
# - Task 16: Configure PubkeyAuthOptions verify-required (already done)
# - Task 17: Disable root login (already done)
# - Task 18: Restrict SSH to user 'ronan' (already done)
# - Task 19: Disable SSH agent forwarding (AllowAgentForwarding no)
# - Task 20: Configure connection timeouts (LoginGraceTime, MaxAuthTries, ClientAlive*)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
HARDENED_CONFIG="$SCRIPT_DIR/sshd_config.hardened"
SSHD_CONFIG="/etc/ssh/sshd_config"
BACKUP_DIR="$HOME/.ssh/sshd_backups"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo "=========================================="
echo "SSH Server Hardening Script for macOS"
echo "=========================================="
echo ""

# Check if hardened config exists
if [[ ! -f "$HARDENED_CONFIG" ]]; then
    echo -e "${RED}Error: Hardened config not found at $HARDENED_CONFIG${NC}"
    exit 1
fi

# Create backup directory
mkdir -p "$BACKUP_DIR"

# Backup current config with timestamp
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_FILE="$BACKUP_DIR/sshd_config.backup.$TIMESTAMP"

echo "Step 1: Creating backup of current sshd_config..."
sudo cp "$SSHD_CONFIG" "$BACKUP_FILE"
echo -e "${GREEN}Backup created: $BACKUP_FILE${NC}"
echo ""

# Test the hardened config syntax
echo "Step 2: Testing hardened config syntax..."
if sudo sshd -t -f "$HARDENED_CONFIG"; then
    echo -e "${GREEN}Config syntax is valid${NC}"
else
    echo -e "${RED}Config syntax error! Aborting.${NC}"
    exit 1
fi
echo ""

# Show the changes being made
echo "Step 3: Changes to be applied:"
echo "  - PasswordAuthentication: yes -> no"
echo "  - AllowAgentForwarding: yes -> no"
echo "  - LoginGraceTime: 2m -> 60"
echo "  - MaxAuthTries: 6 -> 3"
echo "  - ClientAliveInterval: 0 -> 300"
echo "  - ClientAliveCountMax: 3 -> 2"
echo ""

# Confirm before applying
read -p "Apply these changes? (y/N) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Aborted."
    exit 0
fi
echo ""

# Apply the hardened config
echo "Step 4: Applying hardened configuration..."
sudo cp "$HARDENED_CONFIG" "$SSHD_CONFIG"
echo -e "${GREEN}Configuration applied${NC}"
echo ""

# Test the applied config
echo "Step 5: Verifying applied configuration..."
if sudo sshd -t; then
    echo -e "${GREEN}Applied config is valid${NC}"
else
    echo -e "${RED}Error in applied config! Restoring backup...${NC}"
    sudo cp "$BACKUP_FILE" "$SSHD_CONFIG"
    echo "Backup restored. Please check the hardened config file."
    exit 1
fi
echo ""

# Restart SSH daemon
echo "Step 6: Restarting SSH daemon..."
echo -e "${YELLOW}Note: If you're connected via SSH, you may be disconnected.${NC}"
echo -e "${YELLOW}Ensure you have physical access or another way to log in.${NC}"
read -p "Continue with SSH restart? (y/N) " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    sudo launchctl stop com.openssh.sshd
    sleep 1
    sudo launchctl start com.openssh.sshd
    echo -e "${GREEN}SSH daemon restarted${NC}"
else
    echo -e "${YELLOW}Skipped SSH restart. Run manually:${NC}"
    echo "  sudo launchctl stop com.openssh.sshd"
    echo "  sudo launchctl start com.openssh.sshd"
fi
echo ""

echo "=========================================="
echo -e "${GREEN}SSH Hardening Complete!${NC}"
echo "=========================================="
echo ""
echo "Security changes applied:"
echo "  [x] Password authentication disabled"
echo "  [x] Keyboard-interactive authentication disabled"
echo "  [x] PubkeyAuthOptions verify-required enabled"
echo "  [x] Root login disabled"
echo "  [x] SSH restricted to user 'ronan'"
echo "  [x] Agent forwarding disabled"
echo "  [x] Connection timeouts configured"
echo ""
echo "Backup location: $BACKUP_FILE"
echo ""
echo -e "${YELLOW}IMPORTANT: Test SSH login with YubiKey before closing this session!${NC}"
echo "  ssh ronan@localhost"
echo ""
