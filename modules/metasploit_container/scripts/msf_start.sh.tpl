#!/bin/bash

exec > log.txt 2>&1

while :;
    do
    apt update && apt upgrade -y
    apt install curl gpg ncat -y 
    { ./msfinstall.sh && command -v msfconsole >/dev/null; } || { echo "install failed"; exit 1; }
        until 
            echo | nc -w 10 ${target_ip} 22 >/dev/null 2>&1; do
            echo "waiting for ${target_ip} port 22"
            sleep 1
        done
echo "preparing msf attack"
msfconsole -r attack.rc
tail -f /dev/null 
done