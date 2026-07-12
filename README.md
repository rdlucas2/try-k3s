# try-k3s

A minimal NixOS flake that provisions a bare-bones machine: just enough to
get on the network (wired or WiFi) plus a running [k3s](https://k3s.io)
single-node cluster, ready to pull public images from `ghcr.io` out of the
box (no registry auth needed for public images — k3s's bundled containerd
just needs working DNS/internet, which this config provides).

## Layout

- `flake.nix` — defines the `bare-k3s` nixosConfiguration
- `modules/base.nix` — bootloader, locale, SSH, a sudo-capable `admin` user
- `modules/networking.nix` — NetworkManager (DHCP on wired; WiFi configured
  interactively, no credentials stored in this repo)
- `modules/k3s.nix` — enables `services.k3s`, required sysctls/kernel
  modules, firewall ports
- `hosts/bare-k3s/` — the one host: `configuration.nix` (hostname),
  `disko.nix` (declarative disk partitioning), `hardware-configuration.nix`
  (placeholder — see below)

## Before you deploy

1. Put your real SSH public key in `modules/base.nix` (replace the
   `ssh-ed25519 AAAA...` placeholder). Password auth and root login over
   SSH are disabled.
2. In `hosts/bare-k3s/disko.nix`, set `disk.main.device` to the real disk
   on the target machine (e.g. `/dev/nvme0n1`). **This disk will be wiped.**

## Option A: automated install with nixos-anywhere (recommended)

Boot the target machine into any Linux with SSH reachable (the standard
NixOS installer ISO works fine), then from your workstation:

```
nix run github:nix-community/nixos-anywhere -- \
  --flake .#bare-k3s root@<target-ip>
```

This partitions the disk per `disko.nix`, installs NixOS, and regenerates
`hardware-configuration.nix` for you automatically. Reboot, then log in as
`admin` over SSH.

## Option B: manual install

1. Boot the target machine from the [NixOS installer ISO](https://nixos.org/download).
2. Partition the disk yourself (or apply `disko.nix` manually with
   `nix run github:nix-community/disko -- --mode disko ./hosts/bare-k3s/disko.nix`).
3. Clone this repo onto the booted installer (or copy it over).
4. Generate the real hardware config:
   ```
   nixos-generate-config --no-filesystems --root /mnt
   ```
   and replace `hosts/bare-k3s/hardware-configuration.nix` with the result.
5. Install:
   ```
   nixos-install --flake .#bare-k3s
   ```
6. Reboot.

## After first boot

- Wired ethernet gets an address automatically via DHCP.
- For WiFi, SSH in and run:
  ```
  nmtui
  ```
  or non-interactively:
  ```
  nmcli device wifi connect "<SSID>" password "<password>"
  ```
- Check k3s is up and grab the kubeconfig:
  ```
  systemctl status k3s
  sudo cat /etc/rancher/k3s/k3s.yaml   # kubeconfig, world-readable per --write-kubeconfig-mode=644
  kubectl get nodes
  ```
- Try pulling a public GHCR image:
  ```
  kubectl run test --image=ghcr.io/<owner>/<image>:<tag> --restart=Never
  ```

## Notes

- `traefik` (k3s's bundled ingress) is disabled by default via
  `--disable=traefik` in `modules/k3s.nix` to keep the machine bare-bones —
  remove that flag if you want it back.
- Firewall opens 22 (SSH), 6443 (k3s API), 10250 (kubelet), 8472/udp
  (flannel VXLAN). Adjust in `modules/k3s.nix` if you add more nodes or
  services.
