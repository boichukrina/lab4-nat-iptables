#!/bin/bash
# capture ICMP from PC2 on LAN side (lan0) and WAN side (enp0s3), without and with NAT
cd ~/lab4-nat
RULE="POSTROUTING -s 192.168.50.0/24 -o enp0s3 -j MASQUERADE"
run() { # $1 = tag
  tcpdump -i lan0 -n -U -w capture/lan_$1.pcap icmp 2>/dev/null &
  tcpdump -i enp0s3 -n -U -w capture/wan_$1.pcap icmp 2>/dev/null &
  sleep 2
  ip netns exec pc2 ping -c3 -W2 8.8.8.8
  sleep 1; pkill -INT tcpdump; sleep 1
}
iptables -t nat -D $RULE 2>/dev/null
run before_nat
iptables -t nat -A $RULE
run after_nat
conntrack -L -p icmp 2>/dev/null | tee logs/conntrack_icmp.txt
