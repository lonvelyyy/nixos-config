{ pkgs, ... }:

{
  imports = [ 
    ./hardware-configuration.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "um750l";

  programs.niri.enable = true;

  users.users."lonvelyyy" = {
    isNormalUser = true;
    description = "lonvelyyy";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  system.stateVersion = "26.05"; 
}
