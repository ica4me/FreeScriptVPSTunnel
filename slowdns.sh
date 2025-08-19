#!/bin/bash
#
#  |══════════════════════════════════════════════════════════════════════════════════════════════════════════════════|
#  • SCRIPT MODIFIED BY JULES FOR SLOWDNS INSTALLATION
#  • BASED ON SCRIPT FROM FN Project Developer @Rerechan02 | @PR_Aiman | @farell_aditya_ardian
#  • Copyright 2024 18 Marc Indonesia [ Kebumen ] | [ Johor ] | [ 上海，中国 ]
#  |══════════════════════════════════════════════════════════════════════════════════════════════════════════════════|
#
clear
red='\e[1;31m'
green='\e[0;32m'
NC='\e[0m'

install_slowdns() {
  cd /root
  rm -rf /etc/slowdns
  git clone https://www.bamsoftware.com/git/dnstt.git
  cd dnstt/dnstt-server
  go build
  mkdir -p /etc/slowdns/
  mv dnstt-server /etc/slowdns/dns-server
  chmod +x /etc/slowdns/dns-server
  /etc/slowdns/dns-server -gen-key -privkey-file /etc/slowdns/server.key -pubkey-file /etc/slowdns/server.pub

  clear
  echo -e "
========================
SlowDNS / DNSTT Settings
========================"
  read -rp "Your Nameserver: " -e Nameserver
  echo -e "$Nameserver" > /etc/slowdns/nsdomain

  rm -f /etc/systemd/system/dnstt.service
  systemctl stop dnstt 2>/dev/null || true
  pkill dns-server 2>/dev/null || true

  cat >/etc/systemd/system/dnstt.service <<END
[Unit]
Description=SlowDNS Service by Jules
After=network.target nss-lookup.target

[Service]
Type=simple
User=root
CapabilityBoundingSet=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
AmbientCapabilities=CAP_NET_ADMIN CAP_NET_BIND_SERVICE
NoNewPrivileges=true
ExecStart=/etc/slowdns/dns-server -udp :5300 -privkey-file /etc/slowdns/server.key $Nameserver 127.0.0.1:22
Restart=on-failure

[Install]
WantedBy=multi-user.target
END

  systemctl daemon-reload
  systemctl enable dnstt
  systemctl start dnstt

  sed -i 's/#AllowTcpForwarding yes/AllowTcpForwarding yes/g' /etc/ssh/sshd_config
  systemctl restart ssh
}

install_firewall() {
  local interface=$(ip route get 8.8.8.8 | awk '/dev/ {print $5}')
  iptables -I INPUT -p udp --dport 5300 -j ACCEPT &>/dev/null
  iptables -t nat -I PREROUTING -i $interface -p udp --dport 53 -j REDIRECT --to-ports 5300
  iptables-save >/etc/iptables.up.rules
  iptables-restore < /etc/iptables.up.rules
  netfilter-persistent save
  netfilter-persistent reload
}

install_slowdns
install_firewall

clear
echo -e ""
echo -e "Installing SlowDNS done..."
echo "done .."
