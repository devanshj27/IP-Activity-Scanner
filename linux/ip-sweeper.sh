local_ip=$(hostname -I | awk '{print $1}')
prefix=$(echo "$local_ip" | cut -d'.' -f1-3)

echo "Current Device IP: $local_ip"
echo "Scanning network: $prefix.100 - $prefix.130"
echo "-----------------------------------"

for i in {100..130}; do
    ip="$prefix.$i"
    if ping -c 1 -W 1 $ip > /dev/null 2>&1; then
        echo "$ip is Reachable: true"
    else
        echo "$ip is Reachable: false"
    fi
done