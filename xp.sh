#!/bin/bash

BIBlack='\033[1;90m'      # Black
# ... (color definitions) ...
NC='\e[0m'

# // Export Color & Information
# ... (exports) ...

# // Root Checking
if [ "${EUID}" -ne 0 ]; then
		echo -e "${EROR} Please Run This Script As Root User !"
		exit 1
fi

# // Check if jq is installed
if ! command -v jq &> /dev/null
then
    echo -e "${INFO} jq is not installed. Installing..."
    apt-get update -y >/dev/null
    if ! apt-get install -y jq; then
        echo -e "${EROR} Failed to install jq. Please install it manually."
        exit 1
    fi
fi

# // Auto Remove Expired Xray Users
config_file="/etc/xray/config.json"
tmp_file="/etc/xray/config.json.tmp"
now=$(date +%Y-%m-%d)

if ! jq --arg now "$now" '
  .inbounds |= map(
    if .settings.clients and (.settings.clients | length > 0) then
      .settings.clients |= map(select(.exp > $now))
    else
      .
    end
  )
' "$config_file" > "$tmp_file"; then
    echo -e "${EROR} Failed to process xray configuration using jq."
    rm -f "$tmp_file"
    exit 1
fi
mv "$tmp_file" "$config_file"
systemctl restart xray

##------ Auto Remove SSH
hariini=`date +%d-%m-%Y`
cat /etc/shadow | cut -d: -f1,8 | sed /:$/d > /tmp/expirelist.txt
totalaccounts=`cat /tmp/expirelist.txt | wc -l`
for((i=1; i<=$totalaccounts; i++ ))
do
tuserval=`head -n $i /tmp/expirelist.txt | tail -n 1`
username=`echo $tuserval | cut -f1 -d:`
userexp=`echo $tuserval | cut -f2 -d:`
userexpireinseconds=$(( $userexp * 86400 ))
tglexp=`date -d @$userexpireinseconds`             
tgl=`echo $tglexp |awk -F" " '{print $3}'`
while [ ${#tgl} -lt 2 ]
do
tgl="0"$tgl
done
while [ ${#username} -lt 15 ]
do
username=$username" " 
done
bulantahun=`echo $tglexp |awk -F" " '{print $2,$6}'`
todaystime=`date +%s`
if [ $userexpireinseconds -ge $todaystime ] ;
then
:
else
userdel --force $username
fi
done
echo -e "[ ${green}INFO${NC} ] Back to menu in 5 sec . . . "
sleep 5
menu
