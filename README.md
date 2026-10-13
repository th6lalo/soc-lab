# SOC Home Lab — Detection & Incident Response

A home Security Operations Center lab: a small monitored environment where I collect logs
from Linux hosts into a SIEM, simulate attacks, detect them, and document each incident.
Built to learn and demonstrate blue-team fundamentals — monitoring, analysis, response
and reporting.

> Everything here runs locally in my own lab. Attacks are simulated only against machines
> I own, for learning purposes.

## What this lab demonstrates

- Standing up a full **SIEM** (Wazuh: indexer + manager + dashboard) from scratch
- Operating the **log pipeline** end to end (endpoint → analysis → index → dashboard)
- **Simulating and detecting attacks** (SSH brute force) and mapping them to **MITRE ATT&CK**
- **Troubleshooting** real failures from logs (service crashes, OOM, boot issues)
- Writing clear **incident reports** — the core deliverable of a SOC analyst

## Structure

```
docs/           how the lab is built (VM, network, log sources, troubleshooting)
detections/     detection logic behind each alert (rules + explanation)
incidents/      incident reports — one per simulated attack
scripts/        attack-simulation / automation tooling
```

## Lab environment

| Component | Detail |
|-----------|--------|
| Host | MacBook Air (Apple Silicon M1), 16 GB RAM |
| Hypervisor | VirtualBox |
| SIEM VM | Ubuntu Server 26.04 LTS (ARM64) — 8 GB RAM, 4 vCPU, 40 GB |
| SIEM | Wazuh 4.14 all-in-one (indexer + manager + dashboard + Filebeat) |
| Access | SSH (NAT port-forward 2222→22); dashboard via SSH tunnel to `https://localhost:8443` |

Full build and architecture: **[docs/lab-setup.md](docs/lab-setup.md)**.

## Incidents

| # | Attack simulated | Detected by | MITRE | Report |
|---|------------------|-------------|-------|--------|
| INC-001 | SSH brute force | Wazuh rules 5503 / 5710 / 2502 | T1110 | [report](incidents/incident-001-ssh-brute-force.md) |

## Roadmap

- [ ] Enroll a separate **Wazuh agent** (second monitored endpoint)
- [ ] Add a **Windows host** + Sysmon as a log source
- [ ] Write **custom detection rules**
- [ ] More attack simulations (File Integrity Monitoring, port scan, suspicious PowerShell)
- [ ] **Active Response** (auto-block brute-force source IP)

## Status

🚧 In progress — SIEM operational, first detection documented. Expanding coverage next.
