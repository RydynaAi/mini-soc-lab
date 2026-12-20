# Mini SOC - Security Operations Center Lab

A home Security Operations Center lab built with **Wazuh**, **Sysmon**, and the **Cowrie** SSH honeypot. It monitors Windows and Linux endpoints, detects attacks in near real time with custom rules mapped to MITRE ATT&CK, captures attacker behavior through a honeypot, and documents a response playbook for every detection.

![Wazuh](https://img.shields.io/badge/SIEM-Wazuh%204.14-blue)
![Sysmon](https://img.shields.io/badge/Telemetry-Sysmon-informational)
![Cowrie](https://img.shields.io/badge/Honeypot-Cowrie%203.1-orange)
![MITRE](https://img.shields.io/badge/Framework-MITRE%20ATT%26CK-red)
![NIST](https://img.shields.io/badge/IR-NIST%20SP%20800--61-lightgrey)
![License](https://img.shields.io/badge/License-MIT-green)

![Mini SOC Overview dashboard](screenshots/01-dashboard-overview.png)

## Highlights

- 4-VM lab on an isolated host-only network with no internet or home LAN access
- Centralized collection of Sysmon, Windows Security, PowerShell, Linux auth, FIM, and honeypot logs
- **19 custom detection rules** across 5 attack categories, each mapped to MITRE ATT&CK
- 12 attack simulations used to validate every rule end to end
- 5 incident response playbooks following the NIST SP 800-61 lifecycle
- A dedicated SOC dashboard for alerts, techniques, and honeypot activity
- Fully scripted deployment of the server, agents, honeypot, and detections

## Architecture

```mermaid
flowchart LR
    subgraph HOST["Windows 11 Host - VirtualBox"]
        ANALYST["SOC Analyst<br/>192.168.56.1"]
        subgraph LAB["Isolated Host-Only Network 192.168.56.0/24"]
            KALI["Kali Linux<br/>Attacker<br/>.40"]
            WIN["Windows 11<br/>Sysmon + Agent<br/>.20"]
            LNX["Ubuntu 24.04<br/>Agent + Cowrie<br/>.30"]
            WZ["Wazuh Server<br/>Manager, Indexer, Dashboard<br/>.10"]
        end
    end
    KALI -- "SMB brute force" --> WIN
    KALI -- "SSH brute force :2200" --> LNX
    KALI -- "Honeypot :22" --> LNX
    WIN -- "1514/tcp" --> WZ
    LNX -- "1514/tcp" --> WZ
    ANALYST -- "HTTPS" --> WZ
```

Full details: [docs/architecture.md](docs/architecture.md)

| Component | Role |
|---|---|
| Wazuh 4.14 (all-in-one) | SIEM: log analysis, correlation, alerting, dashboard |
| Sysmon + SwiftOnSecurity config | Detailed Windows process, network, and file telemetry |
| Windows Script Block Logging | Full PowerShell content visibility |
| Wazuh FIM | Real-time integrity monitoring of sensitive data and sudoers |
| Cowrie 3.1 | Medium-interaction SSH honeypot with JSON logging |
| Kali Linux | Controlled attack simulation |

## Detection Rules

| Rule ID | Name | MITRE | Level |
|---|---|---|---|
| 100100 | SSH brute force against valid accounts | T1110.001 | 10 |
| 100101 | SSH brute force with non-existent users | T1110.003 | 10 |
| 100110 | Windows logon brute force | T1110.001 | 10 |
| 100200 | Encoded PowerShell command | T1059.001, T1027 | 12 |
| 100201 | PowerShell download cradle | T1059.001, T1105 | 12 |
| 100202 | PowerShell execution policy bypass / hidden window | T1059.001, T1564.003 | 8 |
| 100203 | Suspicious PowerShell script block | T1059.001 | 12 |
| 100300 | Account added to local Administrators | T1098 | 12 |
| 100301 | New local Windows account | T1136.001 | 10 |
| 100310 | Linux account added to sudo/admin/wheel | T1098 | 12 |
| 100311 | New Linux user account | T1136.001 | 10 |
| 100400 | Sensitive file changed, added, or deleted | T1565.001 | 12 |
| 100401 | Sudoers configuration changed | T1548.003 | 12 |
| 100501 | Honeypot connection | T1046 | 5 |
| 100502 | Honeypot login failure | T1110 | 6 |
| 100503 | Honeypot brute force | T1110.001 | 10 |
| 100504 | Honeypot login success | T1078 | 12 |
| 100505 | Attacker command on honeypot | T1059.004 | 12 |
| 100506 | Attacker file download on honeypot | T1105 | 14 |

Rule sources: [wazuh/rules](wazuh/rules)

## Detection Results

| Test | Simulated attack | Rule fired | Screenshot |
|---|---|---|---|
| T-01 | SSH brute force with Hydra | 100100 | [view](screenshots/02-ssh-bruteforce.png) |
| T-03 | SMB logon brute force with NetExec | 100110 | _screenshot coming soon_ |
| T-04 | Encoded PowerShell | 100200 | _screenshot coming soon_ |
| T-06 | PowerShell download cradle | 100201, 100203 | _screenshot coming soon_ |
| T-07 | New Windows admin account | 100300, 100301 | _screenshot coming soon_ |
| T-08 | New Linux sudo user | 100310, 100311 | [view](screenshots/07-new-admin-linux.png) |
| T-09 | Sensitive file tampering | 100400 | [view](screenshots/08-fim.png) |
| T-12 | Honeypot session with commands and download | 100504-100506 | [view](screenshots/09-honeypot-session.png) |

Full test matrix and procedures: [docs/attack-simulations.md](docs/attack-simulations.md)

## Incident Response Playbooks

| Playbook | Covers |
|---|---|
| [PB-01 Brute Force](playbooks/PB-01-brute-force.md) | 100100, 100101, 100110 |
| [PB-02 Suspicious PowerShell](playbooks/PB-02-suspicious-powershell.md) | 100200-100203 |
| [PB-03 New Admin Account](playbooks/PB-03-new-admin-account.md) | 100300-100311 |
| [PB-04 File Integrity Violation](playbooks/PB-04-file-integrity-violation.md) | 100400, 100401 |
| [PB-05 Honeypot Activity](playbooks/PB-05-honeypot-activity.md) | 100501-100506 |

Each playbook follows the NIST SP 800-61 lifecycle: triage, containment, eradication, recovery, and lessons learned, with an evidence checklist.

## Quick Start

> Prerequisites: VirtualBox with four VMs on an isolated host-only network (see [docs/lab-setup.md](docs/lab-setup.md)).

```bash
git clone https://github.com/RydynaAi/mini-soc-lab.git
cd mini-soc-lab
```

On the Wazuh server and the Linux endpoint:

```bash
sudo bash scripts/server/install-wazuh.sh
sudo bash scripts/server/deploy-detections.sh
sudo bash scripts/linux/install-agent.sh 192.168.56.10
sudo bash scripts/linux/install-cowrie.sh
```

On the Windows endpoint (elevated PowerShell):

```powershell
.\scripts\windows\Install-Endpoint.ps1 -ManagerIp 192.168.56.10
```

Step-by-step guide: [docs/lab-setup.md](docs/lab-setup.md)

## Repository Structure

```
mini-soc-lab/
├── dashboards/          Exported Wazuh dashboard (ndjson)
├── docs/                Architecture, setup, simulations, dashboard guide
├── playbooks/           Incident response playbooks
├── screenshots/         Detection evidence
├── scripts/
│   ├── server/          Wazuh install and detection deployment
│   ├── linux/           Linux agent and Cowrie honeypot
│   └── windows/         Windows agent, Sysmon, audit policy
├── simulations/         Safe attack simulation scripts
├── tests/               wazuh-logtest rule unit tests
└── wazuh/
    ├── rules/           Custom detection rules
    └── shared/          Centralized agent group configuration
```

## Skills Demonstrated

- SIEM deployment and administration (Wazuh manager, indexer, dashboard)
- Endpoint telemetry engineering (Sysmon, audit policy, Script Block Logging, FIM)
- Detection engineering: custom rules, correlation, frequency thresholds, MITRE ATT&CK mapping
- Deception technology and honeypot log integration
- Adversary emulation in a controlled environment
- Incident response planning based on NIST SP 800-61
- Security dashboarding and documentation

## Safety and Ethics

All attack simulations were performed only against virtual machines I own, inside an isolated host-only network with no route to the internet or my home network. No honeypot in this lab is exposed to the internet.

## Future Work

- Wazuh active response to block brute-force sources automatically
- Threat intelligence enrichment with CDB lists built from honeypot IOCs
- Atomic Red Team coverage for additional ATT&CK techniques
- Alert forwarding to a case management platform

## License

Released under the [MIT License](LICENSE). Wazuh, Sysmon, and Cowrie are distributed under their own licenses.

## Author

**Rudyna Al-Qarni** - [GitHub @RydynaAi](https://github.com/RydynaAi)
