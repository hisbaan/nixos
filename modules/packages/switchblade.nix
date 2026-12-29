{
  perSystem = { pkgs, lib, ... }: {
    packages.switchblade = pkgs.stdenv.mkDerivation rec {
      pname = "switchblade";
      version = "0.1.4";

      src = pkgs.fetchurl {
        url = "https://github.com/anomalyco/switchblade/releases/download/v${version}/switchblade-${version}-linux-x64";
        hash = "sha256-3Y5DGB22AuQgFn2z9qSgzCp/VIwpCQ7a5/YXYbdyC3E=";
      };

      dontUnpack = true;

      nativeBuildInputs = [ pkgs.autoPatchelfHook ];
      buildInputs = with pkgs; [
        stdenv.cc.cc.lib
        cairo
        libpng
        harfbuzz
        fontconfig
        freetype
        wayland
        libxkbcommon
        libxcb
      ];

      # Loaded with dlopen at runtime.
      runtimeDependencies = with pkgs; [
        dbus
        gdk-pixbuf
        (lib.getLib glib)
        librsvg
        libglvnd
        vulkan-loader
      ];

      installPhase = ''
        runHook preInstall
        install -Dm755 "$src" "$out/bin/switchblade"
        runHook postInstall
      '';

      meta = {
        description = "Keyboard launcher for apps, files and clipboard history";
        homepage = "https://anoma.ly/switchblade/";
        license = lib.licenses.mit;
        platforms = [ "x86_64-linux" ];
        mainProgram = "switchblade";
      };
    };
  };
}
