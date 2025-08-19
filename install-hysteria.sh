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
echo -e "${INFO} Hysteria 2 Installation"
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

# Create directories
mkdir -p /etc/hysteria

# Generate self-signed certificate
echo -e "${INFO} Generating self-signed certificate..."
openssl genrsa -out /etc/hysteria/server.key 2048
openssl req -new -x509 -days 3650 -key /etc/hysteria/server.key -subj "/C=CN/ST=GD/L=SZ/O=Hysteria, Inc./CN=${domain}" -out /etc/hysteria/server.crt
echo -e "${OKEY} Certificate generated successfully."

# Create config file
cat > /etc/hysteria/config.yaml <<EOF
listen: :${udp_port}

tls:
  cert: /etc/hysteria/server.crt
  key: /etc/hysteria/server.key

auth:
  type: password
  password: ${password}
EOF

if [ -n "$obfs" ]; then
cat >> /etc/hysteria/config.yaml <<EOF

obfs:
  type: salamander
  password: ${obfs}
EOF
fi

# Create systemd service
cat > /etc/systemd/system/hysteria-server.service <<EOF
[Unit]
Description=Hysteria 2 Service
After=network.target

[Service]
Type=simple
User=root
WorkingDirectory=/etc/hysteria
ExecStart=/usr/local/bin/hysteria server -c /etc/hysteria/config.yaml
Restart=on-failure
RestartSec=3
StandardOutput=journal
StandardError=journal

[Install]
WantedBy=multi-user.target
EOF

# Configure iptables
echo -e "${INFO} Configuring iptables..."
iptables -t nat -A PREROUTING -p udp --dport ${udp_port} -j DNAT --to-destination :${udp_port}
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
echo "Password: ${password}"
if [ -n "$obfs" ]; then
echo "OBFS: salamander"
echo "OBFS Password: ${obfs}"
fi
echo "================================="
echo "Client configuration example (config.yaml):"
cat <<EOF
server: ${domain}:${udp_port}
auth: ${password}
tls:
  sni: ${domain}
  insecure: true
EOF
if [ -n "$obfs" ]; then
cat >> /etc/hysteria/client-example.yaml <<EOF
obfs:
  type: salamander
  password: ${obfs}
EOF
fi
