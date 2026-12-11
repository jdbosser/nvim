{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
    flake-utils.url = "github:numtide/flake-utils";
  };
  outputs = {
    self,
    nixpkgs,
    flake-utils,
  }:
    flake-utils.lib.eachDefaultSystem (system: let
      pkgs = import nixpkgs {inherit system;};

      dependencies = [
        pkgs.cowsay
        pkgs.fd
        pkgs.unzip
        pkgs.nixd
        pkgs.lua-language-server
        pkgs.stylua
        pkgs.alejandra
        pkgs.tree-sitter
        pkgs.gcc # gcc needed by tree-sitter
      ] ++ pkgs.lib.optionals pkgs.stdenv.isLinux [
  pkgs.wl-clipboard
];      nvimDev = pkgs.writeShellApplication {
        name = "nvim-dev";
        runtimeInputs = [pkgs.neovim-unwrapped] ++ dependencies;
        text = ''
          exec nvim -u "$PWD/config/init.lua" "$@"
        '';
      };
    in {
      packages = {
        default = pkgs.wrapNeovim pkgs.neovim-unwrapped {
          extraMakeWrapperArgs = ''
            --prefix PATH : "${pkgs.lib.makeBinPath dependencies}"
          '';
          configure = {
            customRC = ''
              lua << EOF
                vim.opt.rtp:prepend("${./config}")
                vim.cmd("source ${./config}/init.lua")
              EOF
            '';
          };
          withNodeJs = true;
        };
      };
      apps = {
        dev = {
          type = "app";
          program = "${nvimDev}/bin/nvim-dev";
        };
      };
    });
}
