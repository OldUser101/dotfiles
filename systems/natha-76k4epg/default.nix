{ pkgs, inputs, ... }:

{
  kernelPackage = pkgs.linuxPackages_testing;
  initrdMods = [
    "xhci_pci"
    "ahci"
    "usb_storage"
    "usbhid"
    "sd_mod"
  ];
  kernelMods = [ "kvm-intel" ];
  kernelParams = [ "amdgpu.ppfeaturemask=0xffffffff" ];
  systemConfig = {
    audio = { };

    boot = {
      type = "efi";
      configLimit = 3;
    };

    fs = {
      type = "efi-default";
      swap.type = "partition";
      autoScrub = [ "/ext/1" ];
      extraConfig = {
        fileSystems."/ext/0" = {
          device = "/dev/disk/by-label/DATA.EXT.0";
          fsType = "btrfs";
          options = [
            "compress=zstd"
            "noatime"
          ];
        };

        fileSystems."/ext/1" = {
          device = "/dev/disk/by-label/DATA.EXT.1";
          fsType = "btrfs";
          options = [
            "compress=zstd"
            "noatime"
          ];
        };
      };
    };

    hardware = {
      bluetooth = { };
      firmware = { };
      graphics.type = "amd";
    };

    i18n = { };

    misc = {
      steam = true;
      update = { };
    };

    network = {
      tailscale = true;
      sshd.users = [ "natha" ];
    };

    print = { };

    security = {
      sudo = { };
      pam.services = [
        "nlock"
      ];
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
        "dialout"
        "networkmanager"
        "input"
      ];
      uid = 1000;
      shell = pkgs.bash;
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICeXZ8vRxqvcxCaOehuxN50MoTp5b7UNRIsn9FvW327x n@ngill.net"
      ];
    }
  ];
  cpuCores = 12;
  extraPackages = [
    inputs.agenix.packages.x86_64-linux.default
  ];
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
