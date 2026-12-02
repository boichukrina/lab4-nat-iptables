#!/bin/bash
# PC1 = host VM (gateway: lan0 192.168.50.1 / enp0s3 WAN), PC2 = namespace pc2 (client)
set -e
ip netns add pc2
ip link add lan0 type veth peer name eth0 netns pc2
ip addr add 192.168.50.1/24 dev lan0
ip link set lan0 up
ip netns exec pc2 ip link set lo up
ip netns exec pc2 ip link set eth0 up
