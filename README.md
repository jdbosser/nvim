# nvim 

For development speed, you can do 
```
nix run .#dev
```
in which case, nix loads neovim (without putting the config directory into a derivation) 
without any config. It points neovim to load the config from the current directory. 

