#!/bin/bash

BIBlack='\033[1;90m'      # Black
BIRed='\033[1;91m'        # Red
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

clear
source /var/lib/scrz-prem/ipvps.conf
if [[ "$IP" = "" ]]; then
domain=$(cat /etc/xray/domain)
else
domain=$IP
fi
tr="$(cat ~/log-install.txt | grep -w "Trojan WS " | cut -d: -f2|sed 's/ //g')"

echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "\E[0;41;36m           TROJAN ACCOUNT          \E[0m"
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"

while true; do
    read -rp "User: " -e user
    if [[ ! "$user" =~ ^[a-zA-Z0-9_]+$ ]]; then
        echo -e "${EROR} Invalid username. Please use only letters, numbers, and underscores."
        continue
    fi
    CLIENT_EXISTS=$(jq --arg user "$user" '.inbounds[].settings.clients[] | select(.email == $user)' /etc/xray/config.json | wc -l)
    if [[ ${CLIENT_EXISTS} -gt 0 ]]; then
        echo -e "${EROR} A client with the specified name was already created, please choose another name."
    else
        break
    fi
done

uuid=$(cat /proc/sys/kernel/random/uuid)
while true; do
    read -p "Expired (days): " masaaktif
    if [[ "$masaaktif" =~ ^[0-9]+$ ]] && [ "$masaaktif" -gt 0 ]; then
        break
    else
        echo -e "${EROR} Invalid input. Please enter a positive integer for the number of days."
    fi
done
exp=`date -d "$masaaktif days" +"%Y-%m-%d"`

# Add the new user to the config file
config_file="/etc/xray/config.json"
tmp_file="/etc/xray/config.json.tmp"

if ! jq '(.inbounds[] | select(.protocol == "trojan").settings.clients) += [{"password": "'"$uuid"'", "email": "'"$user"'", "exp": "'"$exp"'"}]' "$config_file" > "$tmp_file"; then
    echo -e "${EROR} Failed to update xray configuration using jq."
    rm -f "$tmp_file"
    exit 1
fi
mv "$tmp_file" "$config_file"

if ! systemctl restart xray; then
    echo -e "${EROR} Failed to restart xray service. Your configuration might be broken."
    exit 1
fi

cat > /etc/xray/clients/trojan-$user.txt <<-END
====================================================================
             P R O J E C T  O F  N E V E R M O R E S S H
                       [Freedom Internet]
====================================================================
        https://github.com/NevermoreSSH/Blueblue
====================================================================
              Format Trojan WS/GO/GRPC - BBv2
====================================================================

_______________________________________________________
              Link Trojan Account
_______________________________________________________
Link WS : trojan://${uuid}@${domain}:${tr}?path=%2Ftrojan-ws&security=tls&host=${domain}&type=ws&sni=${domain}#TROJAN_WS_${user}
_______________________________________________________
Link GO : trojan-go://${uuid}@${domain}:${tr}?path=%2Ftrojan-ws&security=tls&host=${domain}&type=ws&sni=${domain}#TROJANGO_${user}
_______________________________________________________
Link GRPC : trojan://${uuid}@${domain}:${tr}?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=${domain}#TROJAN_GRPC_${user}
_______________________________________________________
Expired On : $exp

END
trojanlink1="trojan://${uuid}@${domain}:${tr}?path=%2Ftrojan-ws&security=tls&host=${domain}&type=ws&sni=${domain}#TROJAN_WS_${user}"
trojanlink2="trojan-go://${uuid}@${domain}:${tr}?path=%2Ftrojan-ws&security=tls&host=${domain}&type=ws&sni=${domain}#TROJANGO_${user}"
trojanlink4="trojan://${uuid}@${domain}:${tr}?mode=gun&security=tls&type=grpc&serviceName=trojan-grpc&sni=${domain}#TROJAN_GRPC_${user}"
clear
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "\E[0;41;36m           TROJAN ACCOUNT          \E[0m" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "Remarks : ${user}" | tee -a /etc/log-create-user.log
echo -e "Host/IP : ${domain}" | tee -a /etc/log-create-user.log
echo -e "port : ${tr}" | tee -a /etc/log-create-user.log
echo -e "Key : ${uuid}" | tee -a /etc/log-create-user.log
echo -e "Network : ws/grpc" | tee -a /etc/log-create-user.log
echo -e "Path : /trojan-ws" | tee -a /etc/log-create-user.log
echo -e "ServiceName : trojan-grpc" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "Link WS : ${trojanlink1}" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "Link GO : ${trojanlink2}" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "Link GRPC : ${trojanlink4}" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo -e "Expired On : $exp" | tee -a /etc/log-create-user.log
echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m" | tee -a /etc/log-create-user.log
echo "" | tee -a /etc/log-create-user.log
read -n 1 -s -r -p "Press any key to back on menu"

menu
