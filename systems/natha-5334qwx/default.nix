{ pkgs, inputs, ... }:

{
  kernelPackage = pkgs.linuxPackages_latest;
  initrdMods = [
    "ehci_pci"
    "ahci"
    "firewire_ohci"
    "xhci_pci"
    "usb_storage"
    "sd_mod"
    "sr_mod"
    "sdhci_pci"
  ];
  kernelMods = [ ];
  kernelParams = [ ];
  systemConfig = {
    audio = { };

    boot = {
      type = "bios";
      device = "/dev/sda";
    };

    fs = {
      type = "bios-default";
      swap.type = "partition";
    };

    hardware = {
      firmware = { };
      graphics.type = "intel";
    };

    i18n = { };
    misc.update = { };
    network.tailscale = true;
    power.profile = "laptop";

    security = {
      pam.services = [
        "nlock"
      ];
      sudo = { };
    };

    session = {
      greetd = { };
      ngreet = { };
    };

    wayland.niri = true;
  };
  hostMeta.localDotfiles = "/home/natha/.config/olduser101";
  users = [
    {
      name = "natha";
      groups = [
        "wheel"
        "networkmanager"
      ];
      uid = 1000;
      shell = pkgs.bash;
    }
  ];
  cpuCores = 8;
  extraNixosModules = [
    inputs.ngreet.nixosModules.default
    inputs.nlock.nixosModules.default
    inputs.agenix.nixosModules.default
    inputs.lanzaboote.nixosModules.lanzaboote
  ];
  extraHomeManagerModules = [
    inputs.nlock.homeManagerModules.default
    inputs.agenix.homeManagerModules.default
    inputs.wl-overlay.homeManagerModules.wl-overlay
  ];
}
