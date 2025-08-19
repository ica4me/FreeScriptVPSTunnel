#!/bin/bash

# Color definitions
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[0;33m'
NC='\033[0m'
EROR="[${RED} ERROR ${NC}]"
INFO="[${YELLOW} INFO ${NC}]"
OKEY="[${GREEN} OKEY ${NC}]"

# Root check
if [ "${EUID}" -ne 0 ]; then
    echo -e "${EROR} Please Run This Script As Root User !"
    exit 1
fi

clear
echo -e "${INFO} DNSTT (SlowDNS) Installation"
echo "================================="
echo -e "${INFO} Note: You need a domain and you need to create an NS record"
echo -e "${INFO} for a subdomain that points to this server's IP address."
echo "================================="
echo ""

read -p "Enter your Nameserver domain for DNSTT (e.g., ns.yourdomain.com): " Nameserver
if [ -z "$Nameserver" ]; then
    echo -e "${EROR} Nameserver cannot be empty."
    exit 1
fi

# Install dependencies
echo -e "${INFO} Installing dependencies..."
apt-get update >/dev/null
apt-get install -y git golang &>/dev/null
echo -e "${OKEY} Dependencies installed successfully."

# Install dnstt
echo -e "${INFO} Installing dnstt..."
cd /root
rm -rf /etc/slowdns
git clone https://www.bamsoftware.com/git/dnstt.git
cd dnstt/dnstt-server
go build
mkdir -p /etc/slowdns/
mv dnstt-server /etc/slowdns/dns-server
chmod +x /etc/slowdns/dns-server
/etc/slowdns/dns-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub
echo -e "${OKEY} dnstt installed successfully."

# Create systemd service
echo -e "${INFO} Creating systemd service..."
cat >/etc/systemd/system/dnstt.service <<END
[Unit]
Description=DNSTT (SlowDNS) Service
After=network.target nss-lookup.target

[Service]
Type=simple
User=root
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/etc/slowdns/dns-server -udp :5300 -privkey-file /etc/slowdns/server.key ${Nameserver} 127.0.0.1:22
Restart=on-failure

[Install]
WantedBy=multi-user.target
END
echo -e "${OKEY} Systemd service created."

# Configure firewall
echo -e "${INFO} Configuring firewall..."
interface=$(ip route get 8.8.8.8 | awk '/dev/ {print $5}')
iptables -I INPUT -p udp --dport 5300 -j ACCEPT &>/dev/null
iptables -t nat -I PREROUTING -i $interface -p udp --dport 53 -j REDIRECT --to-ports 5300
iptables-save >/etc/iptables.up.rules
netfilter-persistent save
netfilter-persistent reload
echo -e "${OKEY} Firewall configured."

# Enable and start service
echo -e "${INFO} Starting DNSTT service..."
systemctl daemon-reload
systemctl enable dnstt
if ! systemctl start dnstt; then
    echo -e "${EROR} Failed to start DNSTT service."
    journalctl -u dnstt --no-pager -l
    exit 1
fi

echo -e "${OKEY} DNSTT (SlowDNS) server started successfully."
echo ""
echo "================================="
echo "DNSTT (SlowDNS) Connection Info"
echo "================================="
echo "Nameserver: ${Nameserver}"
echo "Public Key: $(cat /etc/slowdns/server.pub)"
echo "================================="
