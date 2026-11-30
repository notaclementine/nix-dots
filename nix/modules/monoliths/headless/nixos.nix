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
        nix-secrets = {
          enable = true;
          extraPackages = [pkgs.age-plugin-fido2-hmac];
          recipientAliases = {
            all-hosts = [
              "ACE"
              "cookie"
              "daiya"
              "escapepod3"
              "fido"
              "lena"
              "murtle"
              "shin"
              "turtle"
              "yubikey"
            ];
            ACE = "age1qa58lk685uwd9s8g3evvh9kyaf48rj0pggnsx6gc8nza4redx52qgrqyc0";
            cookie = "age17tdwsudlll0ykq4xlhpm758nlawnzt43kcefp6af3vkaczperahsqslydt";
            daiya = "age1nur5twlqsdmlqtjwa2809rpj4wtj9hufayuahy4a8r6ayxfk435q25ufcj";
            escapepod3 = "age1vfznp3e6xn0cr2mef2dpd2ml8egp3dx67t80ah4ggdmm5z33ncjqfu55r3";
            fido = "age1m49edxct52q3dw8cx0x44kp9lkgvqd8kdj9wuwrpfugqqegglyks9tf6nk";
            lena = "age1xpg656d826awgldew9svunr9r4r8rdmf8fz7zgjlgmpd809q5flsavsmkd";
            murtle = "age1eqm8wgfpc8aawaxardpypg5gcdluavplfy7gn2qp9tefwauezs2sd69wvl";
            shin = "age1vx67nthmpprcv7mws3rvp6wtqe23td8rkxvexhvay0gvsqse0saqquv2fe";
            turtle = "age16wjhsc4uaf0jnucdx649v95ztjy8645smm33w7z47nlr8378r9tsmj5jnm";
            yubikey = "age10galsk69w2j2s45e00s2zla77ycrstgu9z7avhdrer2jzj3yj9xqp0np50";
          };
          secrets = {
            "gh-token" = {
              recipients = ["all-hosts"];
              mode = "0444";
            };
            "raf-token" = {
              recipients = ["all-hosts"];
              owner = "nobody";
              group = "rafware";
              mode = "0440";
            };
            "nix-cache-key".recipients = ["all-hosts"];
          };
          storage = inputs.super-secret;
        };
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
