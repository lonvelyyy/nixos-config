{ pkgs, ... }:

{
  home.username = "lonvelyyy";
  home.homeDirectory = "/home/lonvelyyy";

  home.stateVersion = "26.05";

  home.packages = with pkgs; [
    alacritty
    fuzzel
  ];
}
