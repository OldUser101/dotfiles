{ hostName, stateVersion }:
{
  pkgs,
  config,
  lib,
  hostMeta,
  ...
}:
let
  assets = ../../../assets;

  sshKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICeXZ8vRxqvcxCaOehuxN50MoTp5b7UNRIsn9FvW327x n@ngill.net";

  hosts = {
    "natha-e2hyref" = {
      programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

      olduser101 = {
        agenix = {
          enable = true;
          identityPaths = [
            "${config.home.homeDirectory}/.ssh/id_ed25519"
          ];
        };

        irssi.enable = true;
        git.sshKey = sshKey;
        htop.showBattery = true;
        wl-overlay.battery = true;

        packages.type = "full";

        niri = {
          autoStart = [
            "${pkgs.swaybg}/bin/swaybg -i ${assets}/wallpapers/room.png -m fill"
          ];

          outputs = {
            "eDP-1" = {
              scale = 1.0;
            };
          };
        };
      };
    };

    "natha-76k4epg" = {
      programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

      olduser101 = {
        agenix = {
          enable = true;
          identityPaths = [
            "${config.home.homeDirectory}/.ssh/id_ed25519"
          ];
        };

        packages.enableGames = true;
        email.enable = true;
        irssi.enable = true;
        git.sshKey = sshKey;
        htop.showGPU = true;

        packages.type = "full";

        niri.autoStart = [
          "${pkgs.swaybg}/bin/swaybg -i ${assets}/wallpapers/room.png -m fill"
        ];
      };
    };

    "natha-5334qwx" = {
      programs.firefox.configPath = "${config.xdg.configHome}/mozilla/firefox";

      home.packages = with pkgs; [
        sonobus

        # this system doesn't fit nicely into the other categories
        prismlauncher
        ascii
        moreutils
        nethack
        unnethack
      ];

      olduser101 = {
        git.sshKey = sshKey;
        htop.showBattery = true;
        wl-overlay.battery = true;

        niri.autoStart = [
          "${pkgs.swaybg}/bin/swaybg -i ${assets}/wallpapers/room.png -m fill"
        ];
      };
    };

    "natha-sdafwca" = {
      # this is a server
      programs.firefox.enable = false;
      services.gnome-keyring.enable = false;
      olduser101 = {
        alacritty.enable = false;
        dunst.enable = false;
        fonts.enable = false;
        fuzzel.enable = false;
        nlock.enable = false;
        qt.enable = false;
        gtk.enable = false;
        wlsunset.enable = false;
        shells.bash.enable = false;
        readline.enable = false;
        packages.type = "server";
        niri.enable = false;
        wl-overlay.enable = false;
      };
    };
  };
in
lib.attrsets.recursiveUpdate {
  imports = [ ./modules.nix ];

  home = {
    inherit stateVersion;
    username = "natha";
    homeDirectory = "/home/natha";
  };

  systemd.user.startServices = true;

  programs.firefox.enable = true;
  services.gnome-keyring.enable = true;
  home.packages = [ pkgs.gcr_3 ];

  olduser101 = {
    packages.type = "minimal";

    shells.bash = {
      shellAliases = {
        update = "systemctl restart pull-updates.service";
        rebuild = "systemctl restart rebuild.service";
        localRebuild = "nixos-rebuild switch --flake ${hostMeta.localDotfiles}#${hostMeta.hostname}";
      };
    };
  };
} (hosts.${hostName} or { })
