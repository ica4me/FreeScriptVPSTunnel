 <p align="center">

<h2 align="center">
This auto installer script is free of charge.
</h2>

<h2 align="center">
Auto Script Install XRAY/SSH Websocket Service
<img src="https://img.shields.io/badge/Release-v3.0-red.svg"></h2>

</p> 
<h2 align="center"> Supported Linux Distribution</h2>
<p align="center">
 <img src="https://d33wubrfki0l68.cloudfront.net/5911c43be3b1da526ed609e9c55783d9d0f6b066/9858b/assets/img/debian-ubuntu-hover.png"width="200"></p>
 
<p align="center">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=debian&label=Debian%2010&message=Buster&color=purple">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=debian&label=Debian%2011&message=Bullseye&color=purple">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=debian&label=Debian%2012&message=Bookworm&color=purple">
</p>

<p align="center">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=ubuntu&label=Ubuntu%2018&message=Lts&color=red">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=ubuntu&label=Ubuntu%2020&message=Lts&color=red">
 <img src="https://img.shields.io/static/v1?style=for-the-badge&logo=ubuntu&label=Ubuntu%2022&message=Lts&color=red">
</p>

<h2 align="center">Network VPN</h2>
<p align="center">
 <img src="https://img.shields.io/badge/Service-SSH_Over_Websocket-success.svg">
 <img src="https://img.shields.io/badge/Service-SSH_UDP_Custom-success.svg">
 <img src="https://img.shields.io/badge/Service-SSH_Dropbear-success.svg">
 <img src="https://img.shields.io/badge/Service-Stunnel4-success.svg">
 <img src="https://img.shields.io/badge/Service-Fail2Ban-brightgreen">
 <img src="https://img.shields.io/badge/Service-OpenVPN-brightgreen">
<p align="center">
 <img src="https://img.shields.io/badge/Service-XRAY_VLESS-success.svg"> 
 <img src="https://img.shields.io/badge/Service-XRAY_VMESS-success.svg"> 
 <img src="https://img.shields.io/badge/Service-XRAY_TROJAN-success.svg">
 <img src= "https://img.shields.io/badge/Service-Websocket-success.svg">
 <img src= "https://img.shields.io/badge/Service-GRPC-success.svg">
 <img src= "https://img.shields.io/badge/Service-Shadowsocks-success.svg">  
<p <p align="center"><img src="https://img.shields.io/badge/Service-Webmin-success.svg">
 <img src="https://img.shields.io/badge/Service-Helium-success.svg">
<p <p align="center"><img src="https://wangchujiang.com/sb/status/stable.svg">



PLEASE MAKE SURE YOUR DOMAIN SETTINGS IN YOUR CLOUDFLARE AS BELOW (SSL/TLS SETTINGS)<br>
<br>

1. Your SSL/TLS encryption mode is Full
2. Enable SSL/TLS Recommender ✅
3. Edge Certificates > Disable Always Use HTTPS (off)

<br>
♦️ For Debian 10 / 11 / 12 For First Time Installation (Update Repo) <br>
 
  ```html
 apt update -y && apt upgrade -y && apt dist-upgrade -y && reboot
  ```
  ♦️ For Ubuntu 18.04 / 20.04 / 22.04 For First Time Installation (Update Repo) <br>
  
  ```html
 apt-get update && apt-get upgrade -y && apt dist-upgrade -y && update-grub && reboot
 ```
♦️ Installation Steps <br>

  ```bash
# 1. Clone the repository
git clone https://github.com/eddyme23/GuruzAIO-SCRIPT.git

# 2. Navigate to the script directory
cd GuruzAIO-SCRIPT

# 3. Run the installation script as root
sudo bash install.sh
  ```
<b>

[ FEATURES ] <br>
<br>
- **SSH & VPN:**
  - OpenSSH
  - Dropbear
  - Stunnel
  - SSH Websocket
  - OpenVPN
- **Xray:**
  - Vmess (Websocket & gRPC)
  - Vless (Websocket & gRPC)
  - Trojan (Websocket & gRPC)
  - Shadowsocks (Websocket & gRPC)
- **New Features:**
  - SlowDNS (DNSTT)
  - UDP Hysteria
- **Other:**
  - BBR Plus
  - Bandwidth Monitor
  - RAM Monitor
  - DNS Changer
  - Netflix Region Checker
  - User Management
  - Auto Reboot
  - Backup & Restore
  - Webmin
<br>

[ PORTS ] <br>
<br>
- **Service Ports:**
  - OpenSSH: 22
  - Dropbear: 109, 143
  - Stunnel (via sslh): 443
  - SSH Websocket (TLS): 443
  - SSH Websocket (Non-TLS): 80
  - Nginx: 81
  - Xray (TLS): 443
  - Xray (Non-TLS): 80
  - SlowDNS: 53, 5300
  - Hysteria: User-defined
- **Internal Ports:**
  - Nginx (for sslh): 8443
  - Stunnel (for sslh): 447
<br>




Original Script by https://github.com/NevermoreSSH/Blueblue