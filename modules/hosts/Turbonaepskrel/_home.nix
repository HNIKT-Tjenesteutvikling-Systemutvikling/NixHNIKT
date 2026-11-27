_: {

  programs.git = {
    enable = true;
    settings.user = {
      Email = "magnus.thoralf.kristiansen@hnikt.no";
      Name = "Turbonaepskrel";
    };
  };

  # Home modules to load
  program = {
    browser = {
      chromium.enable = true;
      zen.enable = true;
    };
    dbeaver.enable = true;
    discord.enable = true;
    gimp.enable = false;
    intellij.enable = true;
    keepass.enable = true;
    remmina.enable = true;
    slack.enable = true;
    spotify.enable = true;
    vscode = {
      enable = true;
      theme = "catppuccinMedium";
    };
    wmware-horizon.enable = true;
    libreoffice.enable = true;
    tilix.enable = true;
  };
}
