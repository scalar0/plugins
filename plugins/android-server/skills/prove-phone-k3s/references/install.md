---
title: Standalone K3s installation on a Linux phone
---

# Install standalone K3s

## Check the live system

Record the hostname, operating system, CPU architecture, kernel, init system, cgroup mounts, free memory, and storage.
Check the node address, route, DNS, overlay support, forwarding, and firewall backend.
Select a stable address that the phone can use after reboot.
Make sure the selected K3s version supports the live architecture and cgroup mode. [K3s requirements](https://docs.k3s.io/installation/requirements)

Use the verified S9 reference for the Nura vendor kernel.
For other phones, use the normal requirements and runtime for their Linux distribution and K3s version.
Use systemd or OpenRC for the service on supported hosts.
If the checks fail, report the missing prerequisite before installation.

Check for an existing K3s service, data directory, or active container workloads.
If the phone already runs the requested standalone server, verify the existing installation.
Before you replace an existing setup or stop workloads, present the exact change for approval.
Store the original firewall and service settings in the private run directory.

## Get and install the release

Use the S9 release pin for that profile.
On other phones, resolve the official stable channel to an exact release and record the tag.
Use the installer source at that tag. [K3s release channels](https://docs.k3s.io/upgrades/manual#release-channels)

Download the binary and the architecture checksum from the same upstream release.
Verify the binary before you transfer it and again before you install it.
On a host with suitable HTTPS tools, the normal pinned installer can download and verify the binary itself.
Use `INSTALL_K3S_VERSION` with that exact tag and `INSTALL_K3S_SKIP_ENABLE=true` to prepare a stopped server.
Use `INSTALL_K3S_SKIP_DOWNLOAD=true` only after you place the verified binary in the install directory.
Pass `server` to the installer.

Set the node name, node address, and data directory in `/etc/rancher/k3s/config.yaml`.
Keep the administrator kubeconfig at mode `0600`.
Use the default local storage provisioner and CoreDNS for the proof.
Disable Traefik, ServiceLB, and metrics-server for the small standalone server.

## Keep the API private

Use the phone's active firewall backend.
Permit local administration and the pod path to the API.
Keep TCP ports `6443` and `10250` and UDP port `8472` closed on external interfaces.
Use SSH and the local kubeconfig for administration.
Verify the external port policy before and after reboot.
If the active firewall cannot give that policy, report its missing capability before you start the service.

On systemd, use `systemctl start k3s` for the first check.
On OpenRC, use `rc-service k3s start`.
Check the process and system log before retrying a failed start.
On systemd, use `systemctl enable k3s` after the initial proof passes.
On OpenRC, use `rc-update add k3s default`.
