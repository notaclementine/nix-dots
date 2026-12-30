{lib, ...}: {
  systems = [
    "aarch64-darwin"
    "aarch64-linux"
    "x86_64-linux"
  ];

  _module.args.not-nix = lib.path.append ../../not-nix;
}
