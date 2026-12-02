#!/bin/bash
# Fault injection for the NAT gateway (PC1) and layered check from PC2
cd ~/lab4-nat
OK="-s 192.168.50.0/24 -o enp0s3 -j MASQUERADE"
chk() { # layered check from PC2: L3 gateway, L3 internet, DNS, HTTP
  g=$(ip netns exec pc2 ping -c1 -W1 192.168.50.1 >/dev/null 2>&1 && echo OK || echo FAIL)
  i=$(ip netns exec pc2 ping -c1 -W2 8.8.8.8 >/dev/null 2>&1 && echo OK || echo FAIL)
  d=$(ip netns exec pc2 getent hosts example.com >/dev/null 2>&1 && echo OK || echo FAIL)
  h=$(ip netns exec pc2 curl -s -o /dev/null -m 4 -w '%{http_code}' http://example.com 2>/dev/null)
  printf "%-34s gateway=%-4s internet=%-4s DNS=%-4s HTTP=%s\n" "$1" $g $i $d "${h:-000}"
}
nat_reset() { iptables -t nat -D POSTROUTING $OK 2>/dev/null; iptables -t nat -A POSTROUTING $OK; }
nat_reset; chk "S0 baseline (all correct)"
sysctl -qw net.ipv4.ip_forward=0; chk "S1 ip_forward=0"; sysctl -qw net.ipv4.ip_forward=1
iptables -P FORWARD DROP; chk "S2 FORWARD policy DROP"; iptables -P FORWARD ACCEPT
iptables -t nat -D POSTROUTING $OK; iptables -t nat -A POSTROUTING -s 192.168.50.0/24 -o enp0s8 -j MASQUERADE; chk "S3 MASQUERADE on wrong iface"
iptables -t nat -D POSTROUTING -s 192.168.50.0/24 -o enp0s8 -j MASQUERADE; iptables -t nat -A POSTROUTING -s 192.168.5.0/24 -o enp0s3 -j MASQUERADE; chk "S4 wrong source subnet in rule"
iptables -t nat -D POSTROUTING -s 192.168.5.0/24 -o enp0s3 -j MASQUERADE; nat_reset
echo "nameserver 192.168.50.99" > /etc/netns/pc2/resolv.conf; chk "S5 wrong DNS server"; echo "nameserver 10.0.2.3" > /etc/netns/pc2/resolv.conf
iptables -t nat -D POSTROUTING $OK; chk "S6 NAT rule missing"; nat_reset
chk "S7 restored (fixed)"
