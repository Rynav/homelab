# Gateway CT 100

```
    |\__/,|   (`\
  _.|o o  |_   ) )
-(((---(((--------
```

---

| Property: | Value |
|:--------|--------:|
| Internal IP | `192.168.0.5` |
| Hostname | `gateway.acme.rynav.xyz` |
| Use cases| `Adguard Home`, `Wireguard`, `Reverse proxy` |


## Notes:
This is running inside as a privileged CT.
```shell
pct create 100 local:vztmpl/alpine-3.24-default_20260714.tar.xz \ 
    --hostname gateway \ 
    --cores 1 \ 
    --memory 2048 \ 
    --swap 1024 \ 
    --rootfs local:32 \ 
    --net0 name=eth0,bridge=vmbr0,firewall=0,gw=192.168.0.1,ip=192.168.0.5/24 \ 
    --nameserver 1.1.1.1 \ 
    --searchdomain acme.rynav.xyz \ 
    --unprivileged 0 \ 
    --features nesting=1,keyctl=1 \ 
    --ostype alpine
```

Additional changes required for wireguard support:
```
vim /etc/pve/lxc/100.conf
---
...
lxc.cgroup2.devices.allow: a
lxc.cap.drop: 
lxc.mount.entry: /dev/net/tun dev/net/tun none bind,create=file
```

To create a root password:
```shell
PVE Host > pct enter 100

CT 100 > passwd
```



### Services

1. [Adguard Home](./composes/adguardhome/docker-compose.yml)
2. [Wireguard](./composes/wireguard/docker-compose.yml)
3. [Nginx Proxy Manager](./composes/npm/docker-compose.yml)