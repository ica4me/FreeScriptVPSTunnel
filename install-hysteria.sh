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
echo -e "${INFO} Hysteria Installation"
echo "================================="
read -p "Enter your domain/host for Hysteria: " domain
read -p "Enter the UDP port for Hysteria: " udp_port
read -p "Enter the password for Hysteria: " password
read -p "Enter the OBFS key for Hysteria (optional): " obfs

if [ -z "$domain" ] || [ -z "$udp_port" ] || [ -z "$password" ]; then
    echo -e "${EROR} Domain, UDP port, and password are required."
    exit 1
fi

# Install Hysteria
echo -e "${INFO} Installing Hysteria..."
latest_version=$(curl -s "https://api.github.com/repos/apernet/hysteria/releases/latest" | grep '"tag_name":' | sed -E 's/.*"([^"]+)".*/\1/')
if [ -z "$latest_version" ]; then
    echo -e "${EROR} Failed to get the latest version of Hysteria."
    exit 1
fi
hysteria_url="https://github.com/apernet/hysteria/releases/download/${latest_version}/hysteria-linux-amd64"
if ! wget -O /usr/local/bin/hysteria "$hysteria_url"; then
    echo -e "${EROR} Failed to download Hysteria."
    exit 1
fi
chmod +x /usr/local/bin/hysteria
echo -e "${OKEY} Hysteria installed successfully."

# Create directories and config file
mkdir -p /etc/hysteria
cat > /etc/hysteria/config.json <<EOF
{
  "listen": ":${udp_port}",
  "protocol": "udp",
  "cert": "/etc/hysteria/hysteria.server.crt",
  "key": "/etc/hysteria/hysteria.server.key",
  "up_mbps": 100,
  "down_mbps": 100,
  "obfs": "${obfs}",
  "auth": {
    "mode": "passwords",
    "config": ["${password}"]
  }
}
EOF

# Generate self-signed certificate
echo -e "${INFO} Generating self-signed certificate..."
openssl genrsa -out /etc/hysteria/hysteria.ca.key 2048
openssl req -new -x509 -days 3650 -key /etc/hysteria/hysteria.ca.key -subj "/C=CN/ST=GD/L=SZ/O=Hysteria, Inc./CN=Hysteria Root CA" -out /etc/hysteria/hysteria.ca.crt
openssl req -newkey rsa:2048 -nodes -keyout /etc/hysteria/hysteria.server.key -subj "/C=CN/ST=GD/L=SZ/O=Hysteria, Inc./CN=${domain}" -out /etc/hysteria/hysteria.server.csr
openssl x509 -req -extfile <(printf "subjectAltName=DNS:${domain}") -days 3650 -in /etc/hysteria/hysteria.server.csr -CA /etc/hysteria/hysteria.ca.crt -CAkey /etc/hysteria/hysteria.ca.key -CAcreateserial -out /etc/hysteria/hysteria.server.crt
echo -e "${OKEY} Certificate generated successfully."

# Create systemd service
cat > /etc/systemd/system/hysteria-server.service <<EOF
[Unit]
Description=Hysteria Service
After=network.target

[Service]
User=root
WorkingDirectory=/etc/hysteria
ExecStart=/usr/local/bin/hysteria server --config /etc/hysteria/config.json
Restart=always
RestartSec=3

[Install]
WantedBy=multi-user.target
EOF

# Configure iptables
echo -e "${INFO} Configuring iptables..."
iptables -t nat -A PREROUTING -i $(ip -4 route ls | grep default | grep -Po '(?<=dev )(\S+)' | head -1) -p udp --dport 10000:65000 -j DNAT --to-destination :${udp_port}
sysctl net.ipv4.ip_forward=1
echo "net.ipv4.ip_forward = 1" > /etc/sysctl.d/30-hysteria.conf
echo -e "${OKEY} iptables configured successfully."

# Enable and start service
echo -e "${INFO} Starting Hysteria service..."
systemctl daemon-reload
systemctl enable hysteria-server >/dev/null 2>&1
if ! systemctl start hysteria-server; then
    echo -e "${EROR} Failed to start Hysteria service."
    journalctl -u hysteria-server --no-pager -l
    exit 1
fi

echo -e "${OKEY} Hysteria server started successfully."
echo ""
echo "================================="
echo "Hysteria Connection Info"
echo "================================="
echo "Domain: ${domain}"
echo "Port: ${udp_port}"
echo "Protocol: udp"
echo "Password: ${password}"
echo "OBFS: ${obfs}"
echo "================================="
