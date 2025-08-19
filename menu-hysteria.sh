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
Hysteria Menu
========================"
echo -e "1. Start Hysteria"
echo -e "2. Stop Hysteria"
echo -e "3. Restart Hysteria"
echo -e "4. Status Hysteria"
echo -e "x. Exit"
echo -e "========================"
read -p "Select an option: " opt
echo -e ""
case $opt in
1)
systemctl start hysteria-server
echo -e "${OKEY} Hysteria Started"
;;
2)
systemctl stop hysteria-server
echo -e "${OKEY} Hysteria Stopped"
;;
3)
systemctl restart hysteria-server
echo -e "${OKEY} Hysteria Restarted"
;;
4)
systemctl status hysteria-server
;;
x)
exit
;;
*)
echo -e "${EROR} Invalid option"
;;
esac
