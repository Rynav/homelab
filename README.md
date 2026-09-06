# Homelab

```
    |\__/,|   (`\
  _.|o o  |_   ) )
-(((---(((--------
```

All services live under `*.acme.rynav.xyz` domain.

---

## Current Setup

| Property | Value |
|:----------|-------:|
| Host | `PVE` |
| CPU | Ryzen 5 5600H |
| GPU | RTX 3050 Laptop GPU |
| RAM | 2x16 Gb Crucial 3200MHz |
| Disk 1 | 512Gb SK Hynix NVMe |
| Disk 2 | 256Gb Intel Optane NVMe |

## Services breakdown

### LXC Containers

| ID | Name | OS | IP | CPU | RAM | Storage | Purpose | Config |
|----|------|----|----|-----|-----|---------|---------|--------|
| 100 | Gateway | Alpine | `192.168.0.5` | 1 Core | 2 Gb | 32 Gb | Wireguard, Adguard Home, Reverse Proxy | [./configs/Gateway](./configs/Gateway/README.md)

### Virtual Machines

| ID | Name | OS | IP | CPU | RAM | Storage | Purpose | Config |
|----|------|----|----|-----|-----|---------|---------|--------|


### Scripts

<details>
<summary>Provision new Alpine CT.</summary>

## This script provisions new Alpine CTs, by installing required packages, adding users and users to groups.
### This needs to be ran as root.
Requirements: curl

[./scripts/provision-alpine.sh](./scripts/provision-alpine.sh)

```
curl -fsSL https://raw.githubusercontent.com/Rynav/homelab/refs/heads/rework/scripts/provision-alpine.sh -o provision-alpine.sh && sh provision-alpine.sh
```

What does this script do:
1. Enabled community repos.
2. Updates packages.
3. Adds: `sudo`, `docker`, `docker-compose`, `vim`, `wget`, `git`.
4. Modifies `/etc/sudoers` and uncomments `%wheel ALL=(ALL:ALL) ALL`.
5. Creates a new user `admin` if it doesn't exists and asks for the password.
6. Adds said user to the `wheel` and `docker` groups.
7. Adds docker to the default rc-service level so it autoruns on system boot and starts the docker.
8. Checks if sshd exists, if not, downloads it and sets the run level to default. If it exists, starts it if its down.
9. Downloads my public ssh keys from `https://github.com/rynav.keys` and appends them to the authorized_keys.
10. Downloads a motd script that display simple system insights.


</details>
