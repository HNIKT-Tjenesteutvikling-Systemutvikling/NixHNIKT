{
  osConfig,
  lib,
  pkgs,
  ...
}:
let
  inherit (osConfig.environment) desktop;
in
{

  programs.git = {
    enable = true;
    settings = {
      user = {
        Email = "joran@lillegaard.com";
        Name = "intervbs";
      };
    };
  };

  home.packages = with pkgs; [
    nitch # system info
  ];

  dconf.settings = {
    "org/gnome/desktop/wm/preferences".button-layout = ":minimize,maximize,close";

    "org/gnome/desktop/interface".show-battery-percentage = true;

    #  "org/gnome/shell".favorite-apps = [
    #    "org.gnome.Nautilus.desktop"
    #    "com.gexperts.Tilix.desktop"
    #    "thunderbird.desktop"
    #    "firefox-devedition.desktop"
    #    "chromium-browser.desktop"
    #    "discord.desktop"
    #    "slack.desktop"
    #    "dbeaver.desktop"
    #    "idea-ultimate.desktop"
    #    "code.desktop"
    #  ];

  };

  # Home modules to load
  program = {
    browser = {
      chromium.enable = true;
      firefox.enable = true;
      zen.enable = true;
    };
    dbeaver.enable = true;
    discord.enable = true;
    gimp.enable = true;
    intellij.enable = true;
    keepass.enable = true;
    remmina.enable = true;
    slack.enable = true;
    ssh.githubKeyFile = "~/.ssh/id_ed25519";
    spotify.enable = false;
    vscode = {
      enable = true;
    };
    wmware-horizon.enable = true;
    libreoffice.enable = true;
    tilix.enable = true;

    # Gnome dconf custom options
    dconf = lib.mkIf (desktop.windowManager == "gnome") {
      pictureUri = "file:///home/dev/Pictures/backgrounds/mario.jpg";
      pictureUriDark = "file:///home/dev/Pictures/backgrounds/mario.jpg";
    };
  };
}
