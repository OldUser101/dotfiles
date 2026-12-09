{
  pkgs,
  inputs,
  system,
  ...
}:

let
  dotfiles-update =
    config:
    pkgs.writeShellScriptBin "dotfiles-update" ''
      set -euo pipefail

      BARE_REPO="/data/git/dotfiles.git"
      BRANCH="master"

      WORKTREE=$(${pkgs.mktemp}/bin/mktemp -d /tmp/gitworktree.XXXXXXX)

      cleanup() {
      	rc=$?

      	${pkgs.git}/bin/git --git-dir="$BARE_REPO" worktree remove -f "$WORKTREE" || true
      	rm -rf "$WORKTREE" || true

      	exit "$rc"
      }

      ${pkgs.git}/bin/git --git-dir="$BARE_REPO" worktree add "$WORKTREE" "$BRANCH"

      trap cleanup EXIT SIGTERM SIGINT

      pushd "$WORKTREE" >/dev/null

      GH_TOKEN=$(cat ${config.age.secrets.gh-access-token.path})

      ${inputs.tack.packages.${system}.default}/bin/tack init --resolver
      RES=$(GH_TOKEN=$GH_TOKEN ${inputs.tack.packages.${system}.default}/bin/tack update)

      if ! ${pkgs.git}/bin/git diff --quiet --exit-code; then
        ${pkgs.git}/bin/git add .
        ${pkgs.git}/bin/git commit -F - <<EOF
      tack: update inputs

      $RES
      EOF
      fi

      popd >/dev/null
    '';

  guestbook = inputs.ngill_net.packages.${system}.guestbook;
in
{
  kernelPackage = pkgs.linuxPackages_latest;
  initrdMods = [
    "ahci"
    "xhci_pci"
    "virtio_pci"
    "virtio_scsi"
    "sd_mod"
    "sr_mod"
    "ext4"
    "virtio_net"
    "virtio_mmio"
    "virtio_blk"
    "9p"
    "9pnet_virtio"
    "virtiofs"
    "virtio_balloon"
    "virtio_console"
    "virtio_rng"
    "virtio_gpu"
  ];
  kernelMods = [ ];
  kernelParams = [ ];
  systemConfig = {
    boot = {
      type = "bios";
      device = "/dev/sda";
    };

    fs = {
      type = "bios-sdafwca";
      swap.type = "partition";
      extraConfig = {
        fileSystems."/data" = {
          device = "/dev/disk/by-label/DATA";
          fsType = "ext4";
        };

        fileSystems."/nix/store" = {
          device = "/dev/disk/by-label/STORE";
          fsType = "ext4";
          neededForBoot = true;
          options = [ "noatime" ];
        };
      };
    };

    i18n.timeZone = "UTC";

    misc.gnomeKeyring = false;

    network = {
      sshd.users = [
        "natha"
        "git"
      ];
      tailscale = true;
    };
  };
  users = [
    {
      name = "natha";
      groups = [
        "wheel"
        "git"
      ];
      uid = 1000;
      shell = pkgs.bash;
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICeXZ8vRxqvcxCaOehuxN50MoTp5b7UNRIsn9FvW327x n@ngill.net"
      ];
    }
    {
      name = "git";
      groups = [
        "git"
      ];
      uid = 1001;
      shell = "${pkgs.git}/bin/git-shell";
      sshKeys = [
        "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICeXZ8vRxqvcxCaOehuxN50MoTp5b7UNRIsn9FvW327x n@ngill.net"
      ];
    }
  ];
  cpuCores = 4;
  extraNixosModules = [
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.agenix.nixosModules.default
    {
      age.secrets.gh-access-token = {
        file = ../../secrets/system/gh-access-token.age;
        mode = "0640";
        owner = "root";
        group = "git";
      };

      networking.firewall.allowedTCPPorts = [
        22
        80
        443
        6697
      ];
      networking.networkmanager.enable = pkgs.lib.mkForce false;

      users.groups.git = {
        name = "git";
        members = [
          "root"
          "natha"
          "git"
          "cgit"
        ];
        gid = 991;
      };

      users.users.guestbook = {
        name = "guestbook";
        createHome = false;
        isNormalUser = false;
        isSystemUser = true;
        group = "guestbook";
        uid = 1002;
      };

      users.groups.guestbook = {
        name = "guestbook";
        members = [
          "guestbook"
        ];
        gid = 992;
      };

      services.tailscale = {
        enable = true;
        openFirewall = true;
        useRoutingFeatures = "server";
      };

      services.caddy = {
        enable = true;
        virtualHosts = {
          "obj.ngill.net".extraConfig = ''
            root * /data/obj

            @files {
              path *.*
            }

            header @files {
              Cache-Control "public, max-age=31536000, immutable"
            }

            file_server browse
          '';
          "multi-scrobbler.ngill.net".extraConfig = ''
            bind 100.107.35.98
            reverse_proxy 127.0.0.1:9078
          '';
          "http://natha-sdafwca.tail48a497.ts.net".extraConfig = ''
            bind 100.107.35.98
            reverse_proxy 127.0.0.1:9078
          '';
          "guestbook.ngill.net".extraConfig = ''
            header {
                Access-Control-Allow-Origin "https://ngill.net"
                Access-Control-Allow-Methods "GET, POST, OPTIONS"
                Access-Control-Allow-Headers "Content-Type"
            }
            @preflight method OPTIONS
            respond @preflight 204
            reverse_proxy 127.0.0.1:8088 {
              header_up X-Real-IP {http.request.remote.host}
            }
          '';
          "znc.ngill.net".extraConfig = ''
            reverse_proxy 127.0.0.1:5000
          '';
          "hydra.ngill.net".extraConfig = ''
            reverse_proxy 127.0.0.1:3000
          '';
          "cache.ngill.net".extraConfig = ''
            reverse_proxy 127.0.0.1:5000
          '';
        };
      };

      systemd.services.caddy = {
        after = [ "tailscaled.service" ];
        requires = [ "tailscaled.service" ];
      };

      services.znc = {
        enable = true;
        mutable = true;
        useLegacyConfig = false;
        openFirewall = false;
        config.LoadModule = [ "webadmin" ];
        modulePackages = with pkgs; [
          zncModules.clientbuffer
        ];
      };

      virtualisation.docker.enable = true;
      environment.systemPackages = with pkgs; [
        docker-compose
      ];

      systemd.services."multi-scrobbler" = {
        enable = true;
        after = [ "docker.service" ];
        requires = [ "docker.service" ];
        path = with pkgs; [
          docker
          docker-compose
        ];
        serviceConfig = {
          WorkingDirectory = "/data/multi-scrobbler";
          ExecStart = "${pkgs.docker}/bin/docker compose up";
          ExecStop = "${pkgs.docker}/bin/docker compose down";
          Restart = "always";
          RemainAfterExit = true;
        };
        wantedBy = [ "multi-user.target" ];
      };

      systemd.services."hillsbot" = {
        enable = true;
        path = with pkgs; [
          nix
          bash
        ];
        serviceConfig = {
          WorkingDirectory = "/data/hillsbot/HillsBot";
          ExecStart = "/data/hillsbot/HillsBot/start_nix.sh";
          Restart = "always";
          RemainAfterExit = true;
        };
        wantedBy = [ "multi-user.target" ];
      };

      systemd.services."guestbook" = {
        enable = true;
        serviceConfig = {
          WorkingDirectory = "/data/ngill";
          ExecStart = "${guestbook}/bin/guestbook";
          Restart = "always";
          RemainAfterExit = true;
        };
        environment = {
          NGILL_NET_GUESTBOOK_ADDR = "127.0.0.1";
          NGILL_NET_GUESTBOOK_PORT = "8088";
          NGILL_NET_GUESTBOOK_LOG_LEVEL = "trace";
          NGILL_NET_GUESTBOOK_STORE = "/data/ngill";
        };
        wantedBy = [ "multi-user.target" ];
      };

      # i can't be bothered okay?
      programs.nix-ld.enable = true;
    }
    {
      services.hydra = {
        enable = true;
        listenHost = "127.0.0.1";
        port = 3000;
        hydraURL = "https://hydra.ngill.net";
        notificationSender = "hydra@localhost";
        useSubstitutes = true;

        queueRunner.grpc = {
          address = "[::1]";
          port = 50051;
        };
      };

      services.hydra-builder = {
        enable = true;
        queueRunnerAddr = "http://[::1]:50051";

        settings = {
          systems = [ "x86_64-linux" ];
          maxJobs = 4;
          buildCores = 4;
          useSubstitutes = true;
        };
      };

      services.nix-serve = {
        enable = true;
        package = pkgs.nix-serve-ng;
        bindAddress = "127.0.0.1";
        port = 5000;
        secretKeyFile = "/var/lib/secrets/cache-priv-key.pem";
      };
    }
    {
      nix = {
        settings.auto-optimise-store = true;
        gc = {
          automatic = true;
          dates = "daily";
          options = "--delete-older-than 7d";
        };
      };
    }
    ({ config, ... }: {
      environment.systemPackages = [
        (dotfiles-update config)
      ];

      systemd.timers."dotfiles-update" = {
        enable = true;
        wantedBy = [ "timers.target" ];
        timerConfig = {
          OnCalendar = "*-*-* 05:42:00 UTC";
          Persistent = true;
          Unit = "dotfiles-update.service";
        };
      };

      systemd.services."dotfiles-update" = {
        path = with pkgs; [
          git
          openssh
          inputs.tack.packages.${system}.default
        ];
        serviceConfig = {
          Type = "oneshot";
          User = "git";
          Group = "git";
          ExecStart = "${dotfiles-update config}/bin/dotfiles-update";
          RemainAfterExit = false;
        };
      };
    })
    (import ./cgit.nix { inherit pkgs; })
  ];
  extraHomeManagerModules = [
    inputs.nlock.homeManagerModules.default
    inputs.way-edges.homeManagerModules.default
    inputs.agenix.homeManagerModules.default
    inputs.wl-overlay.homeManagerModules.wl-overlay
    inputs.mango.hmModules.mango
  ];
}
