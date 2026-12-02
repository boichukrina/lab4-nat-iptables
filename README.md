# Lab 4 — NAT with iptables + network troubleshooting (DHCP/NAT)

Бойчук Ірина Ігорівна, ІО-33. «Тестування та контроль якості (QA) вбудованих систем».

Stand: PC1 = Ubuntu VM (gateway, DHCP + NAT), PC2 = network namespace `pc2` connected to PC1 only.

| Path | Content |
|---|---|
| `scripts/` | stand setup, capture before/after NAT, fault-injection troubleshooting |
| `config/` | `dhcpd_lab4.conf`, `iptables.rules` (persistent NAT rule), saved `iptables_nat.rules` |
| `capture/` | `lan_*`/`wan_*` pcaps before and after NAT |
| `logs/` | dhclient log, conntrack table, troubleshooting results |
| `docs/` | `TEST-PLAN.md`, `TEST-CASES.md`, `DEFECT-REPORTS.md` |
| `report/` | lab report (PDF) |

Key result: without MASQUERADE PC2 packets leave with source 192.168.50.50 and get no reply (conntrack `[UNREPLIED]`); with the rule the WAN side shows 10.0.2.15 and pings succeed.
