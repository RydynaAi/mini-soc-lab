# Lab Setup Guide

Estimated time: one working day for the build, half a day for testing and screenshots.

## Phase 1 - Isolated Network and VMs

### Requirements

| VM | 32 GB host | 16 GB host | Disk |
|---|---|---|---|
| wazuh-server | 8 GB RAM, 4 vCPU | 6 GB RAM, 2 vCPU | 50 GB |
| windows-endpoint | 4 GB RAM, 2 vCPU | 3 GB RAM, 2 vCPU | 60 GB |
| linux-endpoint | 2 GB RAM, 1 vCPU | 1.5 GB RAM, 1 vCPU | 25 GB |
| kali | 2 GB RAM, 2 vCPU | 2 GB RAM, 1 vCPU | 30 GB |

On a 16 GB host, run Kali only during attack simulations.

### Downloads

- VirtualBox 7.1 or newer
- Ubuntu Server 24.04 LTS ISO
- Windows 11 Enterprise Evaluation ISO (Microsoft Evaluation Center)
- Kali Linux VirtualBox image

### Host-only network

1. VirtualBox > File > Tools > Network Manager > Host-only Networks.
2. Use or create an adapter with IPv4 `192.168.56.1/24`.
3. Disable its DHCP server.

### Per-VM network

| Adapter | Type | When |
|---|---|---|
| Adapter 1 | Host-only | Always |
| Adapter 2 | NAT | Installation only, then uncheck **Cable Connected** |

### Static IPs on Ubuntu VMs

`/etc/netplan/50-lab.yaml` on wazuh-server (use `.30` on linux-endpoint):

```yaml
network:
  version: 2
  ethernets:
    enp0s3:
      addresses: [192.168.56.10/24]
    enp0s8:
      dhcp4: true
```

```bash
sudo chmod 600 /etc/netplan/50-lab.yaml
sudo netplan apply
```

On Windows and Kali set the host-only adapter to `192.168.56.20/24` and `192.168.56.40/24` with no gateway.

## Phase 2 - Wazuh Server

```bash
git clone <your-repo-url> mini-soc-lab && cd mini-soc-lab
sudo bash scripts/server/install-wazuh.sh
```

Open `https://192.168.56.10` from the host and log in as `admin` with the printed password.

## Phase 3 - Deploy Detections and Agent Groups

Run before installing agents so the `windows` and `linux` groups exist:

```bash
sudo bash scripts/server/deploy-detections.sh
```

## Phase 4 - Endpoints

Linux endpoint:

```bash
sudo bash scripts/linux/install-agent.sh 192.168.56.10
```

Windows endpoint (PowerShell as Administrator):

```powershell
Set-ExecutionPolicy -Scope Process Bypass -Force
.\scripts\windows\Install-Endpoint.ps1 -ManagerIp 192.168.56.10
```

Verify on the server:

```bash
sudo /var/ossec/bin/agent_control -l
```

Both agents must show `Active`.

## Phase 5 - Honeypot

```bash
sudo bash scripts/linux/install-cowrie.sh
```

From this point, administer linux-endpoint with `ssh -p 2200 user@192.168.56.30`.

## Phase 6 - Isolate

Disconnect the NAT adapter on every VM, then confirm from each VM:

```bash
ping -c 2 8.8.8.8
ping -c 2 <home-router-ip>
ping -c 2 192.168.56.10
```

The first two must fail and the third must succeed.

## Phase 7 - Validate and Attack

1. Run the offline checks in [tests/logtest-samples.md](../tests/logtest-samples.md).
2. Run the live simulations in [attack-simulations.md](attack-simulations.md).
3. Build the dashboard in [dashboard.md](dashboard.md).
4. Capture screenshots listed in the README.
