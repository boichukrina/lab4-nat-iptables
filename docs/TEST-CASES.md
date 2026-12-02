# DHCP/NAT Test Cases

Layered check from PC2: `gateway` = ping 192.168.50.1, `internet` = ping 8.8.8.8, `DNS` = resolve example.com, `HTTP` = curl code.

| ID | Title | Steps | Expected | Actual | Status |
|---|---|---|---|---|---|
| TC-DHCP-01 | PC2 gets lease | `dhclient -v eth0` on PC2 | DORA; 192.168.50.50-100; router .1; DNS 10.0.2.3 | 192.168.50.50, default via 192.168.50.1 | Passed |
| TC-NAT-01 | Local link PC1<->PC2 | ping both ways, `ip neigh` | 0% loss, ARP entry present | 0% loss, entry in `ip neigh` (DELAY) | Passed |
| TC-NAT-02 | No NAT rule (S6 / before NAT) | delete MASQUERADE, ping 8.8.8.8 from PC2 | (negative) no reply; conntrack UNREPLIED | 100% loss, `[UNREPLIED]`, src 192.168.50.50 on WAN | Failed -> DEF-NAT-01 |
| TC-NAT-03 | NAT enabled | add `-A POSTROUTING -s 192.168.50.0/24 -o enp0s3 -j MASQUERADE` | Internet works, src translated to 10.0.2.15 | 3/3 replies; WAN shows 10.0.2.15 | Passed |
| TC-NAT-04 | Forwarding off (S1) | `ip_forward=0` | traffic forwarded | internet FAIL | Failed -> DEF-NAT-02 |
| TC-NAT-05 | FORWARD policy DROP (S2) | `iptables -P FORWARD DROP` | traffic forwarded | internet FAIL | Failed -> DEF-NAT-03 |
| TC-NAT-06 | Wrong out interface (S3) / wrong source subnet (S4) | `-o enp0s8` / `-s 192.168.5.0/24` | NAT applies | internet FAIL in both | Failed -> DEF-NAT-04 |
| TC-DHCP-02 | Wrong DNS from DHCP (S5) | resolver 192.168.50.99 | name resolves | internet OK, DNS FAIL, HTTP 000 | Failed -> DEF-DHCP-02 |
| TC-NAT-07 | Persistence | delete rule, `iptables-restore --noflush < /etc/iptables.rules` | rule is back, ping google.com works | rule restored, 2/2 replies | Passed |
| TC-NAT-08 | Fixed state (S7) | restore all settings | gateway/internet/DNS OK, HTTP 200 | OK / OK / OK / 200 | Passed |
| TC-DHCP-00 | Wrong `option routers` (lab 3, variant 0) | router .254 | working gateway | ping 100% loss, ARP unanswered | Failed -> DEF-DHCP-00 |
