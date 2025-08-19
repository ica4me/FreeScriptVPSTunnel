#!/bin/bash
# =========================================
# Quick Setup | Script Setup Manager
# Edition : Stable Edition V1.0
# Auther  : NevermoreSSH
# (C) Copyright 2022
# =========================================
# // Export Color & Information
export RED='\033[0;31m'
export GREEN='\033[0;32m'
export YELLOW='\033[0;33m'
export BLUE='\033[0;34m'
export PURPLE='\033[0;35m'
export CYAN='\033[0;36m'
export LIGHT='\033[0;37m'
export NC='\033[0m'

# // Export Banner Status Information
export EROR="[${RED} EROR ${NC}]"
export INFO="[${YELLOW} INFO ${NC}]"
export OKEY="[${GREEN} OKEY ${NC}]"
export PENDING="[${YELLOW} PENDING ${NC}]"
export SEND="[${YELLOW} SEND ${NC}]"
export RECEIVE="[${YELLOW} RECEIVE ${NC}]"

# // Export Align
export BOLD="\e[1m"
export WARNING="${RED}\e[5m"
export UNDERLINE="\e[4m"

# // Root Checking
if [ "${EUID}" -ne 0 ]; then
		echo -e "${EROR} Please Run This Script As Root User !"
		exit 1
fi

set_dns() {
    DNS_SERVERS=$1
    sed -i -e "s/#DNS=/DNS=${DNS_SERVERS}/g" -e "s/DNS=.*/DNS=${DNS_SERVERS}/g" /etc/systemd/resolved.conf
    systemctl restart systemd-resolved
}

clear
echo -e "\033[0;34m======================================\033[0m"
echo -e "\E[44;1;39m          • DNS CHANGER •           \E[0m"
echo -e "\033[0;34m======================================\033[0m"
echo -e ""
echo -e "  \033[1;91m1)\033[0m \033[1;33mDNS For Gaming (Cloudflare)\033[0m"
echo -e "  \033[1;91m2)\033[0m \033[1;33mDNS For Streaming (Google)\033[0m"
echo -e "  \033[1;91m3)\033[0m \033[1;33mDNS For Browsing (OpenDNS)\033[0m"
echo -e "  \033[1;91m4)\033[0m \033[1;33mReset DNS To Default\033[0m"
echo -e ""
echo -e "  \033[1;91mSelect one of the options above\033[0m"
echo -e ""
read -p "Type your choice [ 1 - 4 ] : " dns
case $dns in
1)
set_dns "1.1.1.1 1.0.0.1"
echo "DNS For Gaming Success To Change"
exit
;;
2)
set_dns "8.8.8.8 8.8.4.4"
echo "DNS For Streaming Success To Change"
exit
;;
3)
set_dns "208.67.222.222 208.67.220.220"
echo "DNS For Browsing Success To Change"
exit
;;
4)
sed -i -e "s/DNS=.*/#DNS=/g" /etc/systemd/resolved.conf
systemctl restart systemd-resolved
echo "Reset DNS To Default Success"
exit
;;
*)
echo "Options Not Found"
sleep 0.5
/usr/bin/dns
exit
;;
esac
