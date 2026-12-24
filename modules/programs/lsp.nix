{
  # Language servers and formatters
  flake.modules.nixos.lsp = { pkgs, ... }: {
    environment.systemPackages = with pkgs; [
      bash-language-server
      clang-tools
      docker-compose-language-service
      emmet-language-server
      intelephense
      jdt-language-server
      ltex-ls-plus
      lua-language-server
      nil
      openscad-lsp
      prettierd
      pyright
      rust-analyzer
      stylua
      tailwindcss-language-server
      taplo
      typescript-language-server
      typescript
      yaml-language-server
      yamlfmt
      zls
    ];
  };
}
