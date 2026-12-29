{
  inputs,
  self,
  moduleWithSystem,
  ...
}: {
  flake.nixosModules.headless = moduleWithSystem (
    {inputs', ...}: {
      config,
      lib,
      pkgs,
      ...
    }: {
      disabledModules = [
        "programs/tack.nix"
        "services/bootvine.nix"
      ];
      imports = [
        inputs.bootvine.nixosModules.default
        inputs.cade.nixosModules.default
        inputs.hjem.nixosModules.default
        inputs.nix-secrets.nixosModules.default
        inputs.nixdg-ninja.nixosModules.nixdg-ninja
        inputs.nixos-core.nixosModules.default
        inputs.tack.nixosModules.default
        self.commonModules.headless
        self.nixosModules.secret-assertions
        self.nixosModules.secrets
        self.nixosModules.substituters
      ];
      boot.zfs.forceImportRoot = lib.mkDefault false;
      environment = {
        sessionVariables = {
          MANPAGER = "nvim -n --cmd 'set laststatus=0 nonumber noruler noshowcmd' +Man!";
          NH_ELEVATION_STRATEGY = "run0";
        };
        systemPackages = with pkgs; [
          cryptsetup
          e2fsprogs
          patchelf
          sbctl
          sshfs
          usbutils
          waypipe
          wl-clipboard
        ];
      };
      fonts = {
        enableDefaultPackages = false;
        fontDir.enable = true;
        fontconfig = {
          enable = true;
          defaultFonts = {
            emoji = ["Noto Color Emoji"];
            monospace = ["AtkynsonMono Nerd Font Mono"];
            sansSerif = ["Atkinson Hyperlegible Next"];
            serif = ["Merriweather"];
          };
        };
      };
      networking = {
        dhcpcd.enable = false;
        firewall.trustedInterfaces = ["tailscale0"];
        networkmanager.enable = lib.mkForce false;
        nftables.enable = true;
        useDHCP = false;
      };
      nix = {
        extraOptions = ''
          !include ${config.security.nix-secrets.secrets."gh-token".path}
        '';
        settings = {
          auto-allocate-uids = true;
          auto-optimise-store = true;
          use-cgroups = true;
          experimental-features = [
            "auto-allocate-uids"
            "cgroups"
          ];
          trusted-users = [
            "root"
            "@wheel"
          ];
        };
      };
      programs = {
        bat.enable = true;
        git.enable = true;
        nh = {
          enable = true;
          package = inputs'.nh.packages.default;
          clean = {
            enable = true;
            extraArgs = "--keep-since 4d --keep 10";
          };
        };
        ssh = {
          startAgent = true;
          knownHosts."[git.notashelf.dev]:33".publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIGGK5gXiYMOaN7quJwoZOsAhNJNCNnup/XbGqOjwRAaI";
          extraConfig = ''
            Host git.notashelf.dev
              HostName git.notashelf.dev
              IdentitiesOnly yes
              IdentityFile ${config.security.nix-secrets.secrets."raf-token".path}
              Port 33
              User git
          '';
        };
        tack = {
          enable = true;
          nixConfTokens = true;
        };
        zoxide = {
          enable = true;
          enableFishIntegration = true;
        };
        nano.enable = lib.mkForce false;
        nixdg-ninja.enable = true;
      };
      security = {
        loginDefs.settings.UMASK = "002";
        pam = {
          enableUMask = true;
          loginLimits = [
            {
              domain = "*";
              type = "soft";
              item = "nofile";
              value = "65535";
            }
            {
              domain = "*";
              type = "hard";
              item = "nofile";
              value = "65535";
            }
          ];
        };
        run0 = {
          enable = true;
          sudo-shim.enable = true;
          persistentAuth = {
            enable = true;
            enableRemote = true;
          };
        };
        sudo.enable = false;
      };
      services = {
        fwupd.enable = true;
        gnome.gnome-keyring.enable = lib.mkForce false;
        openssh = {
          enable = true;
          openFirewall = false;
          settings = {
            PermitRootLogin = "no";
            KbdInteractiveAuthentication = false;
          };
        };
        resolved = {
          enable = true;
          settings.Resolve.LLMNR = "false";
        };
        tailscale = {
          openFirewall = true;
          useRoutingFeatures = "client";
        };
      };
      system = {
        nixos-core = {
          enable = true;
          components = {
            bootStage1.enable = false;
            extraUtilsCommand.enable = false;
            initialRamdisk.enable = false;
            nixosInitCompat.enable = true;
          };
        };
        stateVersion = "25.11";
        tools = {
          nixos-rebuild.enable = false;
          nixos-generate-config.enable = false;
          nixos-build-vms.enable = false;
          nixos-install.enable = false;
          nixos-option.enable = false;
        };
      };
      systemd = {
        network = {
          enable = true;
          links."10-ethernet" = {
            matchConfig = {
              Type = "ether";
              Kind = "!*";
            };
            linkConfig = {
              WakeOnLan = "magic";
              NamePolicy = "keep kernel database onboard slot path";
              AlternativeNamesPolicy = "database onboard slot path";
              MACAddressPolicy = "persistent";
            };
          };
          networks."10-ethernet" = {
            linkConfig = {
              RequiredForOnline = "routable";
            };
            matchConfig.Name = "en*";
            networkConfig = {
              DHCP = "ipv4";
              IPv6AcceptRA = true;
            };
            routingPolicyRules = [
              {
                Family = "ipv4";
                Table = "main";
                Priority = 5200;
                SuppressPrefixLength = 0;
              }
            ];
          };
        };
        services."user@".serviceConfig.LimitMEMLOCK = "infinity";
        user.services."dbus-org.freedesktop.secrets".enable = false;
      };
      users.groups = {
        la-famille.gid = 2018;
        rafware.gid = 6767;
      };
      xdg.mime = {
        enable = true;
        defaultApplications = {
          "application/x-desktop" = "nvim.desktop";
          "text/markdown" = "nvim.desktop";
          "text/plain" = "nvim.desktop";
        };
      };
    }
  );
}
