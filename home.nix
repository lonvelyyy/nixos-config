{ pkgs, ... }:

{
  home.username = "lonvelyyy";
  home.homeDirectory = "/home/lonvelyyy";

  home.stateVersion = "26.05";

  programs.noctalia.enable = true;  
  programs.noctalia.systemd.enable = true;

  xdg.configFile."niri/config.kdl".source = ./home/niri/config.kdl;

  home.packages = with pkgs; [
    alacritty
    fuzzel
  ];
}
