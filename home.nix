{ pkgs, ... }:

{
  home.username = "lonvelyyy";
  home.homeDirectory = "/home/lonvelyyy";

  home.stateVersion = "26.05";

  programs.noctalia.enable = true;  
  programs.noctalia.systemd.enable = true;

  home.packages = with pkgs; [
    alacritty
    fuzzel
  ];
}
