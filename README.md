# Homelab

### A little background
I started my homelab journey, when my brother bought me a dell wyse thin-client. I started with simple home-assistant automations. It was a way to learn some sysadmin skills and polish my linux knowledge.

---

## Current Setup

| Property | Value |
|----------|-------|
| **Host**     | `PVE` |
| **IP**       | ``192.168.0.58`` |
| **CPU**       | ``Intel Core i5-9500T`` |
| **RAM**       | ``2x16 Gb 3200MHz Crucial`` |
| **Storage**       | ``Lexar NM620 1TB NVMe`` |

## Services breakdown

### LXC Containers

| ID | Name | OS | IP | CPU | RAM | Storage | Purpose | Config |
|----|------|----|----|-----|-----|---------|---------|--------|
| 100 | `Gateway` | Ubuntu 22.04 LTS | `192.168.0.20` | 1 Core | 1 Gb| 32 Gb | Adguard Wireguard | [Gateway](./pve/Gateway)
| 101 | `Media` | Ubuntu 22.04 LTS | `192.168.0.21` | 6 Cores | 8 Gb | 250 Gb| *Arr stack | [Media](./pve/Media)


### Virtual Machines

| ID | Name | OS | IP | CPU | RAM | Storage | Purpose | Config |
|----|------|----|----|-----|-----|---------|---------|--------|
| 102 |Coolify| Alpine 3.21.7 | `192.168.0.173` | 6 Cores | 16 Gb | 128 Gb | Coolify PaaS | [Coolify](./pve/Coolify)
| 103 | dev | Alpine 3.23 | `192.168.0.128` | 1 Core | 4 Gb | 32 Gb | Blank development VM | 
| 104 | prod | Alpine 3.23 | `192.168.0.129` | 1 Core | 4 Gb | 32 Gb | Blank production VM | 
| 105 | jenkins-agent | Alpine 3.23 | `192.168.0.74` | 3 Core | 4 Gb | 32 Gb | Jenkins Agent Runner | [jenkins-agent](./pve/jenkins-agent)



### Notes
Every CTs and VMs get a static ip with the `192.168.0.20` DNS server, meaning the `Gateway` CT container needs to start first.