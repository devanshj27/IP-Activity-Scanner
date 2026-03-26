local_ip=$(hostname -I | awk '{print $1}')
prefix=$(echo "$local_ip" | cut -d'.' -f1-3)

echo "Current Device IP: $local_ip"
echo "Scanning network: $prefix.100 - $prefix.130"
echo "-----------------------------------"

for i in {100..130}; do
    ip="$prefix.$i"
    if ping -c 1 -W 1 "$ip" > /dev/null 2>&1; then
        # Try mDNS
        hostname=$(avahi-resolve --address "$ip" 2>/dev/null | awk '{print $2}')
        # Try NetBIOS
        if [ -z "$hostname" ]; then
            hostname=$(nmblookup -A "$ip" 2>/dev/null | awk "/<00>/ && !/<GROUP>/ {print \$1}" | head -1)
        fi
        # Get MAC from ARP table
        mac=$(arp -n "$ip" 2>/dev/null | awk '/ether/ {print $3}')
        # Lookup manufacturer from MAC (first 3 octets)
        if [ -n "$mac" ]; then
            oui=$(echo "$mac" | tr '[:lower:]' '[:upper:]' | tr -d ':' | cut -c1-6)
            vendor=$(grep -i "^$oui" /usr/share/misc/oui.txt 2>/dev/null | cut -f2 | head -1)
        fi
        # Build output
        label="${hostname:-name not found}"
        extra=""
        [ -n "$mac" ] && extra=" | MAC: $mac"
        [ -n "$vendor" ] && extra="$extra ($vendor)"
        echo "$ip is ACTIVE — $label$extra"
        vendor=""
    fi
done
