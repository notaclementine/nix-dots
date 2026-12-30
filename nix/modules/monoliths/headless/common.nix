{
  inputs,
  moduleWithSystem,
  ...
}: {
  flake.commonModules.headless = moduleWithSystem ({inputs', ...}: {
    config,
    lib,
    pkgs,
    ...
  }: {
    environment = {
      systemPackages = with pkgs; [
        inputs'.dix.packages.default
        inputs'.nib.packages.default
        inputs'.rom.packages.default
        age-plugin-fido2-hmac
        alejandra
        atool
        eza
        fastfetch
        fd
        file
        gh
        httpie
        hy
        jujutsu
        nixfmt
        nixfmt-tree
        p7zip
        ripgrep
        tree
        wget
        yt-dlp
      ];
      variables.MANPAGER = "nvim -n --cmd 'set laststatus=0 nonumber noruler noshowcmd' +Man!";
    };
    fonts.packages = with pkgs; [
      atkinson-hyperlegible-mono
      atkinson-hyperlegible-next
      liberation_ttf
      merriweather
      nerd-fonts.atkynson-mono
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      ubuntu-classic
    ];
    hjem = {
      clobberByDefault = true;
      extraModules = [
        inputs.hjem-rum.hjemModules.default
        ({pkgs, ...}: {
          _module.args.pkgs = lib.mkDefault pkgs;
        })
      ];
    };
    nix = {
      extraOptions = ''
        !include ${config.security.nix-secrets.secrets."gh-token".path}
      '';
      channel.enable = false;
      settings = {
        experimental-features = [
          "flakes"
          "nix-command"
        ];
        trusted-public-keys = [
          "lecache:T6owlM58CGYc8X5xrAMq+IP6ilNWBpWlR8VazPPkjAQ="
        ];
        use-xdg-base-directories = true;
      };
    };
    nixpkgs.config.allowUnfree = true;
    programs = {
      cade.enable = true;
      fish.enable = true;
      gnupg.agent = {
        enable = true;
        enableSSHSupport = false;
      };
      nh = {
        enable = true;
        package = inputs'.nh.packages.default;
        clean = {
          enable = true;
          extraArgs = "--keep-since 4d --keep 10";
        };
      };
    };
    services.tailscale.enable = true;
  });
}
