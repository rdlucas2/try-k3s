{ ... }:
{
  networking.networkmanager.enable = true;
  networking.useDHCP = false;

  # NetworkManager brings up wired interfaces automatically via DHCP.
  # For WiFi, configure interactively after first boot (no secrets stored
  # in this repo):
  #   nmtui
  # or:
  #   nmcli device wifi connect "<SSID>" password "<password>"
  users.users.admin.extraGroups = [ "networkmanager" ];
}
