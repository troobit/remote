#!/bin/bash
# SSH Verbose Logging Setup Script for macOS
# Run with: sudo bash scripts/setup-logging-maintenance.sh

set -e

SSHD_CONFIG_D="/etc/ssh/sshd_config.d"
LOGGING_CONF="$SSHD_CONFIG_D/200-logging.conf"

echo "=== SSH Verbose Logging Setup ==="
echo ""

# Check if already configured
if [ -f "$LOGGING_CONF" ]; then
    echo "Logging config already exists at $LOGGING_CONF"
    cat "$LOGGING_CONF"
    exit 0
fi

# Create logging configuration
echo "[1/3] Creating SSH logging configuration..."
if [ ! -d "$SSHD_CONFIG_D" ]; then
    echo "    Creating sshd_config.d directory..."
    mkdir -p "$SSHD_CONFIG_D"
fi

cat > "$LOGGING_CONF" << 'EOF'
# SSH Logging Configuration
# Added by setup-logging-maintenance.sh
LogLevel VERBOSE
EOF

echo "    Created: $LOGGING_CONF"

# Validate SSH configuration
echo ""
echo "[2/3] Validating SSH configuration..."
if sshd -t; then
    echo "    Configuration syntax is valid."
else
    echo "ERROR: Configuration syntax error! Removing config..."
    rm -f "$LOGGING_CONF"
    exit 1
fi

# Restart SSH daemon
echo ""
echo "[3/3] Restarting SSH daemon..."
launchctl stop com.openssh.sshd 2>/dev/null || true
launchctl start com.openssh.sshd

if launchctl list | grep -q sshd; then
    echo "    SSH daemon restarted successfully."
else
    echo "WARNING: SSH daemon may not be running."
fi

echo ""
echo "=== Setup Complete ==="
echo ""
echo "SSH logging is now set to VERBOSE level."
echo ""
echo "View logs with:"
echo "  log show --predicate 'process == \"sshd\"' --last 1h"
echo ""
echo "See docs/ssh-logging.md for more log commands."
