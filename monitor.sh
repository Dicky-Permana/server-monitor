#!/bin/bash

CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print int(100-$8)}')
RAM=$(free | awk '/Mem:/ {printf("%.0f",$3/$2*100)}')
DISK=$(df -h / | awk 'NR==2 {print $5}')
UPTIME=$(uptime -p)
KERNEL=$(uname -r)
ARCH=$(uname -m)
CONTAINERS=$(docker ps -q | wc -l)
CONTAINERS=$(docker ps --format "{{.Names}}" | paste -sd "," -)

HOSTNAME=$(hostname)
IP=$(hostname -I | awk '{print $1}')
OS=$(grep PRETTY_NAME /etc/os-release | cut -d '"' -f2)

LOAD=$(uptime | awk -F'load average:' '{print $2}' | cut -d, -f1)
USERS=$(who | wc -l)

if systemctl is-active --quiet nginx
then
    NGINX="Online"
else
    NGINX="Offline"
fi

if systemctl is-active --quiet docker
then
    DOCKER="Online"
else
    DOCKER="Offline"
fi

if ping -c 1 8.8.8.8 > /dev/null
then
    INTERNET="Online"
else
    INTERNET="Offline"
fi

cat > stats.json <<EOF
{
  "hostname":"$HOSTNAME",
  "ip":"$IP",
  "os":"$OS",
  "cpu":"$CPU",
  "ram":"$RAM",
  "disk":"$DISK",
  "uptime":"$UPTIME",
  "load":"$LOAD",
  "users":"$USERS",
  "nginx":"$NGINX",
  "docker":"$DOCKER",
  "kernel":"$KERNEL",
  "arch":"$ARCH",
  "internet":"$INTERNET",
  "containers":"$CONTAINERS"
}
EOF
