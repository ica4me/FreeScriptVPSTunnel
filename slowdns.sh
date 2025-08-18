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
echo -e "${INFO} Slow DNS Installation"
echo "================================="
echo -e "${INFO} Note: You need a domain and you need to create an NS record"
echo -e "${INFO} for a subdomain that points to this server's IP address."
echo -e "${INFO} For example, if your domain is mydomain.com and your server IP is 1.2.3.4,"
echo -e "${INFO} you should create an NS record for tunnel.mydomain.com pointing to ns.tunnel.mydomain.com,"
echo -e "${INFO} and an A record for ns.tunnel.mydomain.com pointing to 1.2.3.4."
echo "================================="
echo ""

read -p "Enter your Slow DNS subdomain (e.g., tunnel.mydomain.com): " subdomain
if [ -z "$subdomain" ]; then
    echo -e "${EROR} Subdomain cannot be empty."
    exit 1
fi

read -s -p "Enter a password for the tunnel: " password
if [ -z "$password" ]; then
    echo -e "${EROR} Password cannot be empty."
    exit 1
fi
echo ""

# Install iodine
echo -e "${INFO} Installing iodine..."
apt-get update >/dev/null
if ! apt-get install -y iodine; then
    echo -e "${EROR} Failed to install iodine. Please check your repository."
    exit 1
fi
echo -e "${OKEY} Iodine installed successfully."

# Create systemd service for iodined
cat > /etc/systemd/system/iodined.service <<EOF
[Unit]
Description=iodine DNS Tunnel Server
After=network.target

[Service]
User=root
ExecStart=/usr/sbin/iodined -f -c -P ${password} 10.0.0.1 ${subdomain} -DD
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# Enable and start the service
systemctl enable iodined >/dev/null 2>&1
if ! systemctl start iodined; then
    echo -e "${EROR} Failed to start iodined service. Please check the configuration."
    journalctl -u iodined --no-pager -l
    exit 1
fi

echo -e "${OKEY} Slow DNS server started successfully."
echo ""
echo "================================="
echo "Slow DNS Connection Info"
echo "================================="
echo "Server (your NS record): ${subdomain}"
echo "Password: ${password}"
echo "Client command example:"
echo "iodine -f -P ${password} ${subdomain}"
echo "================================="
