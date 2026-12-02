# DHCP/NAT Test Plan

| | |
|---|---|
| Project | Lab 4: NAT via iptables + network troubleshooting |
| Author | Бойчук Ірина Ігорівна, ІО-33 |
| Date | 02.12.2026 |
| Object under test | Gateway PC1 (Ubuntu VM): isc-dhcp-server 4.4.3-P1 + iptables NAT (MASQUERADE) |

## 1. Scope
In scope: DHCP lease for the client PC2 (address, router, DNS); NAT translation of PC2 traffic to the Internet; rule persistence; fault diagnosis.
Out of scope: IPv6, port forwarding (DNAT), firewall hardening, performance.

## 2. Test environment
- PC1: VM Ubuntu, `enp0s3` 10.0.2.15/24 (VirtualBox NAT, gw 10.0.2.2, DNS 10.0.2.3), `lan0` 192.168.50.1/24.
- PC2: network namespace `pc2` (veth `eth0`), connected only to PC1 (as in the methodology: PC2 sees only PC1).
- Tools: iptables, conntrack, tcpdump/Wireshark, ping, route, getent, curl.

## 3. Test items and approach
| Area | Approach |
|---|---|
| DHCP | DORA check, lease record, options router/DNS |
| NAT | before/after capture on both sides, conntrack table, rule counters |
| Troubleshooting | layered check (L2/L3 gateway -> L3 Internet -> DNS -> HTTP) with injected faults |
| Persistence | `iptables-restore` from `/etc/iptables.rules`, `sysctl.conf` |

## 4. Entry / exit criteria
Entry: stand is up, PC1 has Internet. Exit: all test cases executed, every failed case has a defect report, fixed state (S7) re-tested as Passed.

## 5. Risks
VirtualBox NAT may drop packets with a private source (this is the expected "no NAT" symptom); Docker keeps its own nat/filter chains - they must not be flushed.

## 6. Schedule and result
Executed 02.12.2026 in one session; see `TEST-CASES.md` and `DEFECT-REPORTS.md`.
