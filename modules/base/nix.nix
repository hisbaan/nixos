{ config, ... }:

let
  user = config.my.username;
in

{
  flake.modules.nixos.base = { config, pkgs, ... }: {
    nix.settings.experimental-features = [ "nix-command" "flakes" ];

    programs.nh = {
      enable = true;
      clean.enable = true;
      clean.extraArgs = "--keep-since 4d --keep 3";
      flake = "/home/${user}/nixos";
    };

    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc.lib
        zlib
      ];
    };

    services.fstrim.enable = true;

    services.journald.extraConfig = ''
      SystemMaxUse=500M
    '';

    environment.systemPackages = with pkgs; [
      nix-output-monitor
    ];

    environment.etc."current-system-packages".text =
    let
      packages = builtins.map (p: "${p.name}") config.environment.systemPackages;
      sortedUnique = builtins.sort builtins.lessThan (pkgs.lib.lists.unique packages);
      formatted = builtins.concatStringsSep "\n" sortedUnique;
    in
      formatted;
  };
}
