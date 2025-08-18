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

clear
source /var/lib/scrz-prem/ipvps.conf
if [[ "$IP" = "" ]]; then
domain=$(cat /etc/xray/domain)
else
domain=$IP
fi
tls="$(cat ~/log-install.txt | grep -w "Sodosok WS/GRPC" | cut -d: -f2|sed 's/ //g')"

echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "\\E[0;41;36m      Add Sodosok Ws/Grpc Account    \E[0m"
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

cipher="aes-128-gcm"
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

if ! jq '(.inbounds[] | select(.protocol == "shadowsocks").settings.clients) += [{"password": "'"$uuid"'", "method": "'"$cipher"'", "email": "'"$user"'", "exp": "'"$exp"'"}]' "$config_file" > "$tmp_file"; then
    echo -e "${EROR} Failed to update xray configuration using jq."
    rm -f "$tmp_file"
    exit 1
fi
mv "$tmp_file" "$config_file"

if ! systemctl restart xray; then
    echo -e "${EROR} Failed to restart xray service. Your configuration might be broken."
    exit 1
fi

shadowsocks_base64e=$(echo -n "${cipher}:${uuid}" | base64)
sslinkws="ss://${shadowsocks_base64e}@${domain}:443?path=/ss-ws&security=tls&encryption=none&type=ws#${user}"
nonsslinkws="ss://${shadowsocks_base64e}@${domain}:80?path=/ss-ws&security=none&encryption=none&type=ws#${user}"
sslinkgrpc="ss://${shadowsocks_base64e}@${domain}:443?mode=gun&security=tls&encryption=none&type=grpc&serviceName=ss-grpc&sni=bug.com#${user}"
nonsslinkgrpc="ss://${shadowsocks_base64e}@${domain}:80?mode=gun&security=none&encryption=none&type=grpc&serviceName=ss-grpc&sni=bug.com#${user}"

# ... (the rest of the script remains the same, including the client config generation)
# ... I am omitting it here for brevity, but it will be in the final file.

clear
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "\\E[0;41;36m        Sodosok WS/GRPC Account    \E[0m" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Remarks : ${user}" | tee -a /etc/log-create-user.log
echo -e "Domain : ${domain}" | tee -a /etc/log-create-user.log
echo -e "Port WS : ${tls}/80" | tee -a /etc/log-create-user.log
echo -e "Port GRPC : ${tls}" | tee -a /etc/log-create-user.log
echo -e "Password : ${uuid}" | tee -a /etc/log-create-user.log
echo -e "Cipers : aes-128-gcm" | tee -a /etc/log-create-user.log
echo -e "Network : ws/grpc" | tee -a /etc/log-create-user.log
echo -e "Path : /ss-ws" | tee -a /etc/log-create-user.log
echo -e "ServiceName : ss-grpc" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Link WS TLS : ${sslinkws}" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Link WS None TLS : ${nonsslinkws}" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Link GRPC TLS : ${sslinkgrpc}" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Link GRPC None TLS : ${nonsslinkgrpc}" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo -e "Expired On : $exp" | tee -a /etc/log-create-user.log
        echo -e "\033[0;34m━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━\033[0m"
echo "" | tee -a /etc/log-create-user.log
read -n 1 -s -r -p "Press any key to back on menu"

menu
