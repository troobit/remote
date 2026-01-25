# SSH Logging on macOS

This guide documents SSH log locations and commands for monitoring and troubleshooting SSH connections.

## Log Configuration

SSH logging is configured via `/etc/ssh/sshd_config.d/200-logging.conf`:

```
LogLevel VERBOSE
```

VERBOSE logging provides detailed authentication information including:
- Key types used for authentication
- Failed authentication attempts with reasons
- Session start/end times
- Client IP addresses and ports

## Log Locations

### Primary: Unified Logging System

macOS uses the unified logging system (ASL/os_log). SSH logs are not stored in traditional log files but accessed via the `log` command.

### Viewing SSH Logs

**Recent SSH activity (last hour):**
```bash
log show --predicate 'process == "sshd"' --last 1h
```

**Last 24 hours:**
```bash
log show --predicate 'process == "sshd"' --last 24h
```

**Live monitoring (tail -f equivalent):**
```bash
log stream --predicate 'process == "sshd"' --level info
```

**Authentication failures only:**
```bash
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "Failed"' --last 24h
```

**Successful authentications:**
```bash
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "Accepted"' --last 24h
```

### Legacy System Log

Some SSH messages may also appear in:
```
/var/log/system.log
```

View with:
```bash
grep sshd /var/log/system.log | tail -50
```

## Useful Log Queries

### Connection Attempts by IP

```bash
log show --predicate 'process == "sshd"' --last 24h | grep "Connection from"
```

### Failed Password Attempts (should be none with PasswordAuth disabled)

```bash
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "password"' --last 24h
```

### Key-Based Auth Details

```bash
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "publickey"' --last 24h
```

### Session Duration Analysis

```bash
log show --predicate 'process == "sshd" AND (eventMessage CONTAINS "session opened" OR eventMessage CONTAINS "session closed")' --last 24h
```

## Log Rotation

macOS unified logs are automatically rotated and managed by the system. Logs are retained based on storage pressure and system settings.

To check log retention:
```bash
log config --status
```

## Monitoring Best Practices

1. **Regular review**: Check SSH logs weekly for anomalies
2. **Alert on failures**: Consider setting up a cron job to email failed auth summaries
3. **IP monitoring**: Watch for unknown IP addresses attempting connections
4. **Time analysis**: Connections at unusual hours may indicate compromise

## Example: Daily Security Check

Create a script for daily review:

```bash
#!/bin/bash
# daily-ssh-audit.sh

echo "=== SSH Activity Report for $(date -v-1d +%Y-%m-%d) ==="
echo ""

echo "=== Failed Authentication Attempts ==="
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "Failed"' --start "$(date -v-1d +%Y-%m-%d)" --end "$(date +%Y-%m-%d)"

echo ""
echo "=== Successful Connections ==="
log show --predicate 'process == "sshd" AND eventMessage CONTAINS "Accepted"' --start "$(date -v-1d +%Y-%m-%d)" --end "$(date +%Y-%m-%d)"

echo ""
echo "=== Connection Sources ==="
log show --predicate 'process == "sshd"' --start "$(date -v-1d +%Y-%m-%d)" --end "$(date +%Y-%m-%d)" | grep "Connection from" | sort | uniq -c | sort -rn
```

## Troubleshooting

### No logs appearing

1. Verify SSH daemon is running:
   ```bash
   sudo launchctl list | grep sshd
   ```

2. Verify logging config loaded:
   ```bash
   sudo sshd -T | grep loglevel
   ```

3. Ensure unified logging is enabled:
   ```bash
   log config --status
   ```

### Too much noise

For production systems, consider reducing to `LogLevel INFO` after initial setup and verification.
