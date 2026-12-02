{
    inputs = {
        nixpkgs.url = "github:nixos/nixpkgs/nixos-26.05";
        flake-utils.url = "github:numtide/flake-utils";
    };
    outputs = { self, nixpkgs, flake-utils}:
	
       flake-utils.lib.eachDefaultSystem (system: let 
	   pkgs = import nixpkgs {inherit system;};

	   dependencies = [pkgs.cowsay];

	   nvimDev = pkgs.writeShellApplication {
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
