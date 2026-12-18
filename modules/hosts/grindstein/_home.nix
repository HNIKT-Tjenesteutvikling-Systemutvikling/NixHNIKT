_: {

  programs.git = {
    enable = true;
    settings = {
      user = {
        Email = "torkil.grindstein@hnikt.no";
        Name = "grindstein";
      };
    };
  };

  dconf.settings = {
    "org/gnome/desktop/wm/preferences".button-layout = ":minimize,maximize,close";
  };

  # Home modules to load
  program = {
    anydesk.enable = true;
    browser = {
      chromium.enable = true;
      firefox.enable = true;
      zen.enable = true;
    };
    dbeaver.enable = true;
    dropbox.enable = true;
    gimp.enable = true;
    intellij.enable = true;
    keepass.enable = true;
    libreoffice.enable = true;
    paf.enable = true;
    remmina.enable = true;
    slack.enable = true;
    spotify.enable = true;
    vscode.enable = true;
    wmware-horizon.enable = true;
  };
}
