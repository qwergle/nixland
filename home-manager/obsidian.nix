{ config, pkgs, flake-inputs, ... }@allargs:
{
  programs.obsidian = {
    enable = true;
    vaults.notes.target = "vault";
  };
}
