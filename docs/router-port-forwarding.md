# Router Port Forwarding Configuration for SSH

This guide documents the port forwarding setup for external SSH access to the Mac.

## Network Information

| Setting | Value |
|---------|-------|
| Mac Internal IP | 192.168.4.51 |
| Mac Wi-Fi MAC Address | 14:7d:da:41:dd:39 |
| Router Gateway | 192.168.4.1 |
| SSH Port | 22 |
| Subnet Mask | 255.255.252.0 |

## Step 1: Set Static DHCP Reservation

To prevent the Mac's IP from changing (which would break port forwarding), configure a static DHCP reservation on your router.

1. Access router admin at: http://192.168.4.1
2. Navigate to **DHCP Settings** or **LAN Settings**
3. Find **DHCP Reservation** or **Address Reservation**
4. Add new reservation:
   - **MAC Address**: `14:7d:da:41:dd:39`
   - **IP Address**: `192.168.4.51`
   - **Description**: MacBook Pro SSH Server

## Step 2: Configure Port Forwarding

1. In router admin, navigate to **Port Forwarding** or **Virtual Servers** or **NAT**
2. Add new port forwarding rule:

### Option A: Standard Port (simpler but more targeted by bots)
| Field | Value |
|-------|-------|
| Service Name | SSH |
| External Port | 22 |
| Internal IP | 192.168.4.51 |
| Internal Port | 22 |
| Protocol | TCP |

### Option B: Non-Standard External Port (recommended)
| Field | Value |
|-------|-------|
| Service Name | SSH |
| External Port | 2222 |
| Internal IP | 192.168.4.51 |
| Internal Port | 22 |
| Protocol | TCP |

Using a non-standard external port (e.g., 2222) reduces automated scanning attacks. Connect with:
```bash
ssh -p 2222 ronan@<external-ip>
```

## Step 3: Find Your External IP

```bash
curl -s ifconfig.me
```

Or visit: https://whatismyip.com

**Note**: Most residential IPs change periodically. Consider:
- Dynamic DNS service (No-IP, DuckDNS, Cloudflare DDNS)
- Cloudflare Zero Trust tunnel (recommended for dynamic IPs)

## Step 4: Test External Access

From a device outside your network (e.g., mobile data):

```bash
# If using standard port 22:
ssh ronan@<external-ip>

# If using non-standard port 2222:
ssh -p 2222 ronan@<external-ip>
```

## Security Considerations

This setup has been hardened with:
- [x] YubiKey FIDO2-only authentication (no passwords)
- [x] verify-required PIN enforcement
- [x] Root login disabled
- [x] Agent forwarding disabled
- [x] MaxAuthTries limited to 3

## Alternative: Cloudflare Zero Trust Tunnel

For dynamic IPs or enhanced security, consider using Cloudflare Zero Trust instead of port forwarding:

1. No ports exposed to the internet
2. Automatic HTTPS
3. Access policies and logging
4. Works without static IP

See: https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/use-cases/ssh/

## Troubleshooting

### Connection refused
- Verify port forwarding rule is active
- Check macOS firewall allows SSH
- Verify SSH daemon is running: `sudo launchctl list | grep ssh`

### Connection timeout
- Check external IP is correct (may have changed)
- Verify router firewall isn't blocking inbound
- Confirm ISP doesn't block port 22 (try non-standard port)

### Works locally but not externally
- Port forwarding not configured correctly
- Router firewall blocking inbound connections
- ISP-level NAT (CGNAT) preventing inbound - Cloudflare tunnel required
