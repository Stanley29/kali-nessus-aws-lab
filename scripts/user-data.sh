#!/bin/bash
apt update -y
apt install -y wget

cd /tmp
wget https://www.tenable.com/downloads/api/v2/pages/nessus/files/Nessus-10.12.0-debian10_amd64.deb

dpkg -i Nessus-10.12.0-debian10_amd64.deb || apt install -f -y

systemctl enable nessusd
systemctl start nessusd
