{
  flake.modules.nixos.wg-easy = { pkgs, ... }:
  let
    route = "192.168.10.0/24 via 172.20.0.2";
  in
  {
    # Docker restores the labnet bridge before this route is installed.
    systemd.services.wg-easy-route = {
      description = "Route WireGuard peers through wg-easy on labnet";
      wantedBy = [ "docker.service" ];
      after = [ "docker.service" ];
      partOf = [ "docker.service" ];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.iproute2}/bin/ip route replace ${route}";
        ExecStop = "-${pkgs.iproute2}/bin/ip route del ${route}";
      };
    };
  };
}
