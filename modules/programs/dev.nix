{ inputs, ... }:

{
  flake.modules.nixos.dev = { pkgs, ... }:

    let
      inherit (inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}) claude-code codex;
      nub = inputs.nub.packages.${pkgs.stdenv.hostPlatform.system}.nub;
    in

    {
      nix.settings = {
        substituters = [ "https://cache.numtide.com" ];
        trusted-public-keys = [ "niks3.numtide.com-1:DTx8wZduET09hRmMtKdQDxNNthLQETkc/yaX7M4qK0g=" ];
      };

      environment.systemPackages = with pkgs; [
        atlas
        android-tools
        binutils
        unstable.bun
        chezmoi
        claude-code
        cmake
        codex
        direnv
        gcc
        gdb
        unstable.gh
        git
        gnumake
        go
        lua
        pnpm
        nodejs
        nub
        unstable.opencode
        openssl
        overmind
        unstable.neovim
        postgresql
        python3
        rustup
        smartmontools
        tree-sitter
        uv
        vscode
        yaak
        zellij

        # FHS software
        (let base = appimageTools.defaultFhsEnvArgs; in
          buildFHSEnv ( base // {
            name = "fhs";
            targetPkgs = pkgs:
              (base.targetPkgs pkgs) ++ (with pkgs; [
                # bambu-studio
                # orca-slicer
              ]);
            profile = "export FHS=1";
            runScript = "zsh";
            extraOutputsToInstall = ["dev"];
          })
        )
      ];
    };
}
