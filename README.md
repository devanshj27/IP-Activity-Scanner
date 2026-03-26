# IP Activity Scanner

A lightweight network scanning toolkit that performs a **ping sweep** across a range of IPs on your current local network. It automatically detects the subnet you're connected to, so it works out of the box at any location — no manual configuration needed.

---

## How It Works

1. The script detects the IP address of the device running it
2. It extracts the subnet prefix (e.g. `192.168.0` from `192.168.0.103`)
3. It pings every IP in the range `.100` to `.130` on that subnet
4. Active IPs are reported along with their hostname, MAC address, and manufacturer (depending on the script used)

---

## Scripts Overview

### 🐧 Linux

| Script | Description |
|---|---|
| `ip-sweeper.sh` | Basic sweep — lists every IP in range as reachable `true/false` |
| `ip-sweeper-parallel.sh` | Same as above but runs all pings simultaneously — much faster |
| `ip-sweeper-active.sh` | Only shows **active** IPs, with hostname, MAC address, and vendor info |

---

### `ip-sweeper.sh` — Basic Sweep
Pings each IP one by one and prints whether it is reachable or not.

```
192.168.0.100 is Reachable: false
192.168.0.101 is Reachable: false
192.168.0.102 is Reachable: true
192.168.0.103 is Reachable: true
```

**Best for:** Quick check, simple output, no extra tools needed.

---

### `ip-sweeper-parallel.sh` — Parallel Sweep
Same output as above but all pings fire at the same time in the background, then results are collected at the end.

**Best for:** Speed — scans the full range in ~1–2 seconds instead of 30+.

> ⚠️ Results may print out of order since they finish at different times.

---

### `ip-sweeper-active.sh` — Active Devices with Details
Only prints IPs that are **alive**, and attempts to identify each device by:
- **Hostname** via mDNS (works well with Macs, phones, Linux devices)
- **Hostname** via NetBIOS (works well with Windows/Samba devices)
- **MAC address** via ARP table
- **Vendor/Manufacturer** via nmap's built-in OUI database

```
Current Device IP: 192.168.0.103
Scanning network: 192.168.0.100 - 192.168.0.130
-----------------------------------
192.168.0.104 is ACTIVE — (name not found) | MAC: a4:c3:f0:xx:xx:xx (Apple)
192.168.0.108 is ACTIVE — windows-os | MAC: 00:1a:7d:xx:xx:xx (Intel)
192.168.0.110 is ACTIVE — my-macbook.local
```

**Best for:** Identifying unknown devices on the network.

> ⚠️ Requires `sudo` for MAC address and vendor detection.
> Some devices (smart bulbs, IoT gadgets, routers) don't broadcast a hostname — these will show as `(name not found)`. This is normal.

---

### 🪟 Windows

### `IP-Activity-Scanner_v_0_1.ps1` — PowerShell Sweep
Pings IPs in the `.100–.130` range and reports only the active ones.

```
192.168.0.105 is ACTIVE
192.168.0.112 is ACTIVE
```

> ⚠️ **Note:** The Windows script currently has the subnet prefix hardcoded as `192.168.0`. Update line 12 to match your network if needed:
> ```powershell
> $ip = "192.168.1.$_"  # change to your prefix
> ```

---

## Requirements

### Linux
| Tool | Purpose | Install |
|---|---|---|
| `ping` | Core scanning | Pre-installed |
| `avahi-utils` | mDNS hostname lookup | `sudo apt install avahi-utils` |
| `samba-common` | NetBIOS hostname lookup | `sudo apt install samba-common` |
| `nmap` | MAC + vendor lookup | `sudo apt install nmap` |

### Windows
- PowerShell 5.0+ (pre-installed on Windows 10/11)

---

## Usage

### Linux

```bash
# Make scripts executable (first time only)
chmod +x ip-sweeper.sh ip-sweeper-active.sh ip-sweeper-parallel.sh

# Basic sweep
./ip-sweeper.sh

# Fast parallel sweep
./ip-sweeper-parallel.sh

# Active devices with details (recommended)
sudo ./ip-sweeper-active.sh
```

### Windows

```powershell
powershell -File "IP-Activity-Scanner_v_0_1.ps1"
```

---

## Suggestions & Possible Improvements

- **Widen the scan range** — currently scans `.100–.130`. Changing to `{1..254}` would cover the full subnet
- **Export to file** — pipe output to a `.txt` or `.csv` for logging: `sudo ./ip-sweeper-active.sh | tee scan-results.txt`
- **Auto-detect prefix on Windows** — use `(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike "127.*" }).IPAddress` to make the PowerShell script dynamic like the Linux versions
- **Add open port scanning** — combine with `nmap -p 22,80,443,8080` to see what services are running on active devices
- **Schedule it** — run as a cron job (Linux) or Task Scheduler (Windows) to get periodic network snapshots
- **Flag new devices** — compare scan output against a saved baseline to alert when an unknown device joins the network

---

## Notes

- The scan range `.100–.130` assumes your router assigns DHCP leases in that range. Adjust the range in the script to match your router's DHCP pool if needed.
- Devices that are powered off, blocking ICMP (ping), or on a different VLAN will not appear even if they exist.
