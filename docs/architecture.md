# Lab Architecture

## Network Diagram

```mermaid
flowchart LR
    subgraph HOST["Windows 11 Host - VirtualBox"]
        ANALYST["SOC Analyst<br/>Host browser<br/>192.168.56.1"]
        subgraph LAB["Isolated Host-Only Network 192.168.56.0/24 - no internet, no home LAN"]
            KALI["Kali Linux<br/>Attack simulation<br/>192.168.56.40"]
            WIN["Windows 11 Endpoint<br/>Sysmon + Wazuh Agent<br/>192.168.56.20"]
            LNX["Ubuntu Endpoint<br/>Wazuh Agent + Cowrie<br/>192.168.56.30"]
            WZ["Wazuh Server<br/>Manager + Indexer + Dashboard<br/>192.168.56.10"]
        end
    end

    KALI -- "SMB logon brute force" --> WIN
    KALI -- "SSH brute force :2200" --> LNX
    KALI -- "Honeypot SSH :22 to Cowrie :2222" --> LNX
    WIN -- "Agent events 1514/tcp" --> WZ
    LNX -- "Agent events 1514/tcp" --> WZ
    ANALYST -- "HTTPS 443" --> WZ
```

## Data Flow

```mermaid
flowchart LR
    A["Sysmon / Security / PowerShell<br/>event channels"] --> B["Wazuh Agent<br/>windows group"]
    C["auth.log / syslog<br/>Cowrie JSON log<br/>FIM syscheck"] --> D["Wazuh Agent<br/>linux group"]
    B --> E["Wazuh Manager<br/>decoders + rules"]
    D --> E
    E -->|"Alerts"| F["Wazuh Indexer<br/>wazuh-alerts-*"]
    F --> G["Wazuh Dashboard<br/>Mini SOC Overview"]
    G --> H["Analyst triage<br/>IR playbooks"]
```

## IP Plan

| Host | Role | IP | OS |
|---|---|---|---|
| wazuh-server | SIEM (manager, indexer, dashboard) | 192.168.56.10 | Ubuntu Server 24.04 LTS |
| windows-endpoint | Monitored Windows endpoint | 192.168.56.20 | Windows 11 Enterprise (Evaluation) |
| linux-endpoint | Monitored Linux endpoint + SSH honeypot | 192.168.56.30 | Ubuntu Server 24.04 LTS |
| kali | Attack simulation | 192.168.56.40 | Kali Linux |

## Ports

| Port | Service | Direction |
|---|---|---|
| 443/tcp | Wazuh dashboard | Analyst to server |
| 1514/tcp | Agent event forwarding | Agents to server |
| 1515/tcp | Agent enrollment | Agents to server |
| 55000/tcp | Wazuh API | Server internal |
| 22/tcp | Cowrie honeypot (redirected to 2222) | Attacker to linux-endpoint |
| 2200/tcp | Real SSH administration | Analyst to linux-endpoint |

## Isolation Controls

- All VMs use a VirtualBox host-only adapter with its DHCP server disabled.
- A second NAT adapter is attached only during installation and disconnected afterwards.
- The Kali VM never has a NAT adapter connected during attack simulations.
- No port forwarding is configured from the host or home router to any lab VM.
- The honeypot runs inside the isolated network only. Any internet-facing honeypot must run on a dedicated, hardened cloud server with no other workloads.
