{ config, ... }:

{
  flake.modules.nixos.hyprland = { pkgs, ... }: {
    imports = [ config.flake.modules.nixos.wayland ];

    programs.hyprland = {
      package = pkgs.unstable.hyprland;
      portalPackage = pkgs.unstable.xdg-desktop-portal-hyprland;
      enable = true;
      xwayland.enable = true;
    };

    programs.hyprlock.enable = true;
    services.hypridle.enable = true;
  };
}
