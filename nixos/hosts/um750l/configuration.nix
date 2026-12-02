{ config, gatewayMihomo, lib, pkgs, ... }:

{
  imports = [ 
    ./hardware-configuration.nix
    ../../modules/dual-gateway.nix
    ../../gateways.nix
  ];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "um750l";

  boot.kernelPackages = pkgs.linuxPackages_latest;

  hardware.bluetooth.enable = true;

  networking.firewall.checkReversePath = "loose";

  programs.clash-verge = {
    enable = true;
    serviceMode = true;
    tunMode = true;
    autoStart = true;
    group = "wheel";
  };  

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = false;
  };

  services.tailscale.enable = true;
  services.tailscale.useRoutingFeatures = lib.mkDefault "server";
  services.dualGateway = {
    enable = false;
    mihomoPackage = gatewayMihomo;
    nodeName = "UM750L";
    wanInterface = "enp2s0";
    hotspotInterface = "wlp3s0";
    hotspotConnection = "Omarchy-Hotspot";
    hotspotSubnet = "10.42.0.0/24";
  };

  networking.firewall.interfaces = {
    tailscale0 = {
      allowedTCPPorts = [ 47984 47989 47990 48010 ];
      allowedUDPPorts = [ 47998 47999 48000 48002 48010 ];
    };
  };

  networking.firewall.allowedUDPPorts = [
    config.services.tailscale.port
  ];

  programs.niri.enable = true;

  services.greetd = {
    enable = true;

    settings = {
      initial_session = {
        command = "${config.programs.niri.package}/bin/niri-session";
        user = "lonvelyyy";
      };
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd ${config.programs.niri.package}/bin/niri-session";
        user = "greeter";
      };
    };
  };

  systemd.user.services.niri.enableDefaultPath = false;

  users.users."lonvelyyy" = {
    isNormalUser = true;
    description = "lonvelyyy";
    extraGroups = [ "networkmanager" "wheel" "uinput" ];
    packages = with pkgs; [];
  };

  security.sudo.extraRules = [
    {
      users = [ "lonvelyyy" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];

  system.stateVersion = "26.05"; 
}
