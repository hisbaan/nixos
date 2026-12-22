{ config, ... }:

let
  user = config.my.username;
in

{
  flake.modules.nixos.fanatec = { pkgs, ... }: {
    hardware.hid-fanatecff.enable = true;
    boot.kernelModules = [ "hid-fanatec" ];

    # The driver's udev rules hand range, LEDs, display and tuning-menu attributes to `games`.
    users.groups.games = { };
    users.users.${user}.extraGroups = [ "games" ];

    # calibrate throttle pedal range and wheel deadzone
    services.udev.extraRules =
      let
        # jscal broken-line correction mapping lo..hi onto the full js range.
        jsRange =
          lo: hi:
          let
            centre = toString ((lo + hi) / 2);
            coef = toString (536870912 / ((hi - lo) / 2));
          in
          "1,0,${centre},${centre},${coef},${coef}";

        tools = "${pkgs.linuxConsoleTools}/bin";
        match = product: ''ACTION=="add", SUBSYSTEM=="input", ATTRS{idVendor}=="0eb7", ATTRS{idProduct}=="${product}"'';
        rules =
          {
            product,
            axis,
            min,
            max,
            cal,
          }:
          ''
            ${match product}, KERNEL=="event*", RUN+="${tools}/evdev-joystick --evdev $devnode --axis ${toString axis} --min ${toString min} --max ${toString max}"
            ${match product}, KERNEL=="js*", RUN+="${tools}/jscal -s ${cal} $devnode"
          '';

        # ClubSport V2.5 base. Axes: X, Y, Z, RX, RY, RZ, throttle, rudder, hat0x, hat0y, misc.
        # Throttle on Z: 65535 released, bottoms out around 18673.
        base =
          let
            throttlePressed = 19500;
            throttleReleased = 65000;
            full = jsRange 0 65535;
            stick = jsRange (-128) 128;
            byte = jsRange 0 255;
            signedByte = jsRange (-128) 127;
            hat = jsRange (-1) 1;
          in
          rules {
            product = "0004";
            axis = 2;
            min = throttlePressed;
            max = throttleReleased;
            cal = "11,${full},${full},${jsRange throttlePressed throttleReleased},${stick},${stick},${full},${byte},${signedByte},${hat},${hat},${byte}";
          };

        # ClubSport Pedals over USB. Axes: X (throttle), Y (brake), Z (clutch), RX.
        # Throttle on X: ~5 released, bottoms out around 2946 of 4095.
        usbPedals =
          let
            throttleReleased = 60;
            throttlePressed = 2880;
            full = jsRange 0 4095;
          in
          rules {
            product = "183b";
            axis = 0;
            min = throttleReleased;
            max = throttlePressed;
            cal = "4,${jsRange throttleReleased throttlePressed},${full},${full},${jsRange (-128) 128}";
          };
      in
      base + usbPedals;

    environment.systemPackages = with pkgs; [
      oversteer
      linuxConsoleTools # fftest / evdev-joystick / jstest
    ];
  };
}
