{ pkgs, unstable, ... }:

{
  home.username = "lonvelyyy";
  home.homeDirectory = "/home/lonvelyyy";

  home.stateVersion = "26.05";

  programs.noctalia.enable = true;  
  programs.noctalia.systemd.enable = true;
  programs.noctalia.settings.shell.polkit_agent = true;

  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";

    fcitx5 = {
      waylandFrontend = true;

      addons = with pkgs; [
        fcitx5-rime
        fcitx5-gtk
      ];
      settings.inputMethod = {
        GroupOrder."0" = "Default";
        "Groups/0" = {
          Name = "Default";
          "Default Layout" = "us";
          DefaultIM = "rime";
        };
        "Groups/0/Items/0".Name = "keyboard-us";
        "Groups/0/Items/1".Name = "rime";
      };
    };
  };

  xdg.dataFile."fcitx5/rime/default.custom.yaml".text = ''
    patch:
      schema_list:
        - schema: double_pinyin
  '';
  xdg.dataFile."fcitx5/rime/double_pinyin.custom.yaml".text = ''
    patch:
      "switches/@2/reset": 1
  '';

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "text/html" = "vivaldi-stable.desktop";
      "x-scheme-handler/http" = "vivaldi-stable.desktop";
      "x-scheme-handler/https" = "vivaldi-stable.desktop";
    };
  };

  xdg.configFile."niri/config.kdl".source = ./home/niri/config.kdl;

  programs.kitty = {
    enable = true;
    extraConfig = ''
      include themes/noctalia.conf
    '';
  };

  programs.obsidian = {
    enable = true;
  };

  programs.hermes-agent = {
    enable = true;
    desktop.enable = true;
  };

  home.packages = with pkgs; [
    fuzzel
    vivaldi
    nemo
    glib
    adw-gtk3
    xwayland-satellite
    unstable.qq
    unstable.wechat
    unstable.codex
    unstable.cc-switch
  ];
}
