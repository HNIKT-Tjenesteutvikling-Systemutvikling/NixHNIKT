{ lib, ... }:
{

  programs.git = {
    enable = true;
    settings = {
      user = {
        Email = "jan-magnus.solheim@hnikt.no";
        Name = "5olheim";
      };
      pull.rebase = lib.mkForce false;
      alias = {
        amend = "commit -a --amend";
        fix = "commit -a --fixup HEAD";
        base = "rebase -i --autosquash";
        br = "branch";
        co = "checkout";
        s = "status";
        cm = "commit -m";
        ca = "commit -am";
        dc = "diff --cached";
        p = "pull";
        pp = "push";
        f = "fetch";
        ppf = "push --force-with-lease";
      };
    };
  };

  # Home modules to load
  program = {
    browser = {
      chromium.enable = true;
      firefox.enable = true;
    };
    dbeaver.enable = true;
    gimp.enable = true;
    intellij.enable = true;
    keepass.enable = true;
    libreoffice.enable = true;
    slack.enable = true;
    spotify.enable = true;
    wmware-horizon.enable = true;
    vscode = {
      enable = true;
    };
  };

  dconf.settings = {
    "org/gnome/settings-daemon/plugins/color" = {
      "night-light-enabled" = true;
      "night-light-temperature" = lib.gvariant.mkUint32 3700;
      "night-light-schedule-from" = 6.0;
      "night-light-schedule-to" = 5.0;
    };
  };
}
