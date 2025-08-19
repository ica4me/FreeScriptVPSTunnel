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

clear
echo -e "
========================
SlowDNS Menu
========================"
echo -e "1. Start SlowDNS"
echo -e "2. Stop SlowDNS"
echo -e "3. Restart SlowDNS"
echo -e "4. Status SlowDNS"
echo -e "x. Exit"
echo -e "========================"
read -p "Select an option: " opt
echo -e ""
case $opt in
1)
systemctl start dnstt
echo -e "${OKEY} SlowDNS Started"
;;
2)
systemctl stop dnstt
echo -e "${OKEY} SlowDNS Stopped"
;;
3)
systemctl restart dnstt
echo -e "${OKEY} SlowDNS Restarted"
;;
4)
systemctl status dnstt
;;
x)
exit
;;
*)
echo -e "${EROR} Invalid option"
;;
esac
