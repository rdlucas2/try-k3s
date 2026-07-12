# PLACEHOLDER — this file is hardware-specific and must be regenerated on
# the real target machine; the values below will not work as-is.
#
# If installing manually (booted a NixOS installer yourself and used
# hosts/bare-k3s/disko.nix or your own partitioning), run:
#   nixos-generate-config --no-filesystems --root /mnt
# and copy the result here (disko already supplies the filesystem/fstab
# entries, so --no-filesystems avoids clashing with it).
#
# If deploying with nixos-anywhere, it runs `nixos-generate-config` on the
# target for you and this file gets overwritten automatically — you can
# leave this placeholder in place until then.
{ modulesPath, ... }:
{
  imports = [ (modulesPath + "/installer/scan/not-detected.nix") ];

  boot.initrd.availableKernelModules = [ "ahci" "xhci_pci" "virtio_pci" "sd_mod" "sr_mod" ];
  boot.initrd.kernelModules = [ ];
  boot.kernelModules = [ ];
  boot.extraModulePackages = [ ];

  nixpkgs.hostPlatform = "x86_64-linux";
}
