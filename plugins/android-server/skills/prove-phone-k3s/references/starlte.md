---
title: Nura Galaxy S9 K3s configuration
---

# Configure K3s on the Nura Galaxy S9

Use these settings on the verified community Nura build for the Exynos SM-G960F.
Get the release pin, data mount, and interface from [the S9 profile](../../install-phone-linux/assets/starlte.json).
Confirm the patched 4.9 kernel, cgroup v1 controllers, live OverlayFS support, `crun`, and the legacy iptables tools.
Use the live settings because the installed kernel config can differ from the running kernel.
Confirm that the expected ext4 volume with label `s9-srv` backs `/srv`.
Check that the router reserves the selected address.

## Prepare a stopped server

Copy the current S9 firewall rules and record whether Docker runs or starts at boot.
If Docker has active containers, resolve their disposition before you stop it.
When approved, stop Docker and remove it from the default runlevel during the K3s pilot.
Keep the Docker files for rollback.

Get the pinned ARM64 binary and `sha256sum-arm64.txt` from [the K3s release](https://github.com/k3s-io/k3s/releases/tag/v1.37.3%2Bk3s1).
Use the `k3s-arm64` checksum entry on the host and again on the phone.
Install the verified binary as `/usr/local/bin/k3s`.
Use the installer from the same tag with `INSTALL_K3S_SKIP_DOWNLOAD=true` and `INSTALL_K3S_SKIP_ENABLE=true`.

Replace the node and address placeholders below.
Use this configuration at `/etc/rancher/k3s/config.yaml`.
Use mode `0600`.

```yaml
node-name: SELECTED_NODE
node-ip: RESERVED_IPV4
flannel-iface: wlan0
flannel-backend: vxlan
data-dir: /srv/k3s
default-runtime: crun
snapshotter: overlayfs
default-local-storage-path: /srv/k3s/storage
write-kubeconfig-mode: '0600'
disable:
    - traefik
    - servicelb
    - metrics-server
disable-network-policy: true
kubelet-arg:
    - fail-cgroupv1=false
    - root-dir=/srv/k3s/kubelet
    - system-reserved=cpu=500m,memory=768Mi
    - kube-reserved=cpu=250m,memory=512Mi
kube-proxy-arg:
    - proxy-mode=iptables
```

This profile uses cgroup v1 and runs with Kubernetes NetworkPolicy disabled.
Use trusted workloads on this server.

## Set boot order and firewall rules

Set `rc_need="s9-srv schedtune-off local"` in `/etc/conf.d/k3s`.
The local service restores the full firewall rules during boot.
Start K3s after that restore.

Put the legacy wrapper directory first in the K3s service path.
Preserve the paths that OpenRC adds for its tools.
Write the line below as literal text in `/etc/rancher/k3s/k3s.env`.

```sh
PATH="/usr/local/libexec/iptables-legacy:/usr/local/sbin:/usr/local/bin:$PATH"
```

Insert the four rules below before the existing INPUT rules in the saved IPv4 firewall configuration.
Use the selected phone address in the first rule.
Test the merged file with `iptables-legacy-restore --test`.
Put the same rules in the live INPUT chain in the same order before you start K3s.
When applying individual inserts at position 1, start with the last rule.
Keep the existing IPv6 firewall and external administration settings.

```text
-A INPUT -i cni0 -s 10.42.0.0/16 -d RESERVED_IPV4/32 -p tcp --dport 6443 -j ACCEPT
-A INPUT ! -i lo -p tcp --dport 6443 -j DROP
-A INPUT ! -i lo -p tcp --dport 10250 -j DROP
-A INPUT ! -i lo -p udp --dport 8472 -j DROP
```

Install [the boot check](../scripts/s9-boot-check) at `/etc/rancher/k3s/s9-boot-check`.
In the generated OpenRC service, add this line at the start of `start_pre()`.
Replace the address placeholder with the selected address.

```sh
/etc/rancher/k3s/s9-boot-check RESERVED_IPV4 wlan0 /srv s9-srv || return 1
```

The check requires the real data mount, the reserved address, a stopped Docker service, and the active firewall rules.
Verify that the generated service still calls the check after any installer rerun.
If startup fails, check the supervisor PID and log before retrying.
The initial service can start a supervisor even if OpenRC reports a startup error.
