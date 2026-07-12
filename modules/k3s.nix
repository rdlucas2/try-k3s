{ pkgs, ... }:
{
  boot.kernelModules = [ "overlay" "br_netfilter" ];
  boot.kernel.sysctl = {
    "net.ipv4.ip_forward" = 1;
    "net.bridge.bridge-nf-call-iptables" = 1;
    "net.bridge.bridge-nf-call-ip6tables" = 1;
  };

  services.k3s = {
    enable = true;
    role = "server";
    extraFlags = toString [
      "--write-kubeconfig-mode=644"
      "--disable=traefik"
    ];
  };

  # k3s starts before the network is actually usable otherwise, causing
  # flaky first boots on machines that get their address via DHCP.
  systemd.services.k3s = {
    after = [ "network-online.target" ];
    wants = [ "network-online.target" ];
  };

  networking.firewall = {
    allowedTCPPorts = [ 6443 10250 ];
    allowedUDPPorts = [ 8472 ];
    trustedInterfaces = [ "cni0" "flannel.1" ];
  };

  environment.systemPackages = with pkgs; [ kubectl k9s ];
}
