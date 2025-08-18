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

echo -e "${INFO} Installing sslh..."
apt-get update >/dev/null
if ! apt-get install -y sslh; then
    echo -e "${EROR} Failed to install sslh. Please check your repository."
    exit 1
fi
echo -e "${OKEY} sslh installed successfully."

# Configure sslh
cat > /etc/default/sslh <<EOF
# Default options for sslh initscript
# sourced by /etc/init.d/sslh

RUN=yes

DAEMON_OPTS="--user sslh --listen 0.0.0.0:443 --ssh 127.0.0.1:7443 --ssl 127.0.0.1:8443"
EOF

# Restart sslh
echo -e "${INFO} Restarting sslh service..."
if ! systemctl restart sslh; then
    echo -e "${EROR} Failed to restart sslh service."
    journalctl -u sslh --no-pager -l
    exit 1
fi

echo -e "${OKEY} sslh configured and started successfully."
