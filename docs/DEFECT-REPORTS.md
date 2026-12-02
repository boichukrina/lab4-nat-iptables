# DHCP/NAT Defect Report

Environment for all: Ubuntu VM, iptables, isc-dhcp-server 4.4.3-P1, LAN 192.168.50.0/24, WAN 10.0.2.0/24. Date 02.12.2026.

## DEF-NAT-01 — PC2 has no Internet: NAT rule absent
- Severity/Priority: Major / High
- Steps: delete MASQUERADE; on PC2 `ping 8.8.8.8`
- Expected: replies. Actual: 100% loss; capture on `enp0s3` shows requests with source 192.168.50.50, no replies; `conntrack -L` marks the flow `[UNREPLIED]`.
- Cause: private source address leaves the gateway untranslated.
- Fix: `iptables -t nat -A POSTROUTING -s 192.168.50.0/24 -o enp0s3 -j MASQUERADE`. Status: Closed.

## DEF-NAT-02 — IP forwarding disabled
- Severity: Critical / High. Steps: `sysctl -w net.ipv4.ip_forward=0`, ping 8.8.8.8 from PC2.
- Actual: gateway answers, internet FAIL. Cause: kernel does not route between interfaces.
- Fix: `sysctl -w net.ipv4.ip_forward=1`, persist in `/etc/sysctl.conf`. Status: Closed.

## DEF-NAT-03 — FORWARD policy DROP blocks NAT traffic
- Severity: Major / High. Steps: `iptables -P FORWARD DROP`.
- Actual: internet FAIL although the NAT rule exists. Cause: filter table drops forwarded packets.
- Fix: `iptables -P FORWARD ACCEPT` or an explicit ACCEPT rule for lan0 -> enp0s3 and ESTABLISHED replies. Status: Closed.

## DEF-NAT-04 — MASQUERADE rule does not match the traffic
- Severity: Major / Medium. Variants: `-o enp0s8` (wrong interface), `-s 192.168.5.0/24` (typo in subnet).
- Actual: internet FAIL; rule packet counters stay 0. Cause: rule conditions do not match the flow.
- Fix: correct `-o` / `-s`; verify with `iptables -t nat -L -n -v` (counters grow). Status: Closed.

## DEF-DHCP-02 — DHCP gives an unreachable DNS server
- Severity: Major / Medium. Steps: resolver 192.168.50.99.
- Actual: ping 8.8.8.8 OK, name resolution FAIL, HTTP 000. Cause: wrong `option domain-name-servers`.
- Fix: DNS 10.0.2.3 (or 8.8.8.8) in dhcpd.conf, renew lease. Status: Closed.

## DEF-DHCP-00 — wrong `option routers` (reference, lab 3 variant 0)
- Severity: Major / High. router 192.168.50.254 -> default gateway does not exist, ARP unanswered. See lab3-dhcp-wireshark. Fix: router 192.168.50.1.
