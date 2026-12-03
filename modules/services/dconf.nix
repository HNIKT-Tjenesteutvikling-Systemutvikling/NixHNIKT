_: {
  flake.homeModules.services-dconf =
    {
      osConfig,
      config,
      pkgs,
      lib,
      ...
    }:
    let
      inherit (osConfig.environment) desktop;
      cfg = config.program.dconf;

      autostartPrograms = [
        pkgs.discord
        pkgs.slack
      ];

      monitorsXml = "${config.xdg.configHome}/monitors.xml";
      persistedMonitorsDir = ".local/state/gnome-monitors";
      persistedMonitorsXml = "${config.home.homeDirectory}/${persistedMonitorsDir}/monitors.xml";
    in
    {
      options.program.dconf = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable Gnome configuration";
        };
        cursorSize = lib.mkOption {
          type = lib.types.int;
          default = 24;
          description = "Set cursor size";
        };
        pictureUri = lib.mkOption {
          type = lib.types.str;
          default = "file:///home/dev/Sources/nixhnikt/images/wallpaper.jpg";
          description = "URI of the GNOME desktop background image.";
        };
        pictureOptions = lib.mkOption {
          type = lib.types.str;
          default = "fill";
          description = "Option of the GNOME desktop background image.";
        };
        pictureUriDark = lib.mkOption {
          type = lib.types.str;
          default = "file:///home/dev/Sources/nixhnikt/images/wallpaper.jpg";
          description = "URI of the GNOME desktop background image (dark mode).";
        };
        primaryColor = lib.mkOption {
          type = lib.types.str;
          default = "#B9B5AE";
          description = "Primary color of the GNOME desktop background.";
        };
        colorScheme = lib.mkOption {
          type = lib.types.enum [
            "prefer-dark"
            "default"
          ];
          default = "prefer-dark";
          description = "GNOME interface color scheme";
        };
        enableHotCorners = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable GNOME hot corners";
        };
        screensaverPictureUri = lib.mkOption {
          type = lib.types.str;
          default = "file:///home/dev/Sources/nixhnikt/images/wallpaper.jpg";
          description = "URI of the GNOME screensaver background.";
        };
        screensaverPrimaryColor = lib.mkOption {
          type = lib.types.str;
          default = "#B9B5AE";
          description = "Primary color of the GNOME screensaver background.";
        };
        screensaverSecondaryColor = lib.mkOption {
          type = lib.types.str;
          default = "#000000";
          description = "Secondary color of the GNOME screensaver background.";
        };
      };

      config = lib.mkMerge [
        (lib.mkIf osConfig.service.virt-manager.enable {
          dconf.settings = {
            "org/virt-manager/virt-manager/connections" = {
              autoconnect = [ "qemu:///system" ];
              uris = [ "qemu:///system" ];
            };
          };
        })
        (lib.mkIf (cfg.enable && desktop.windowManager == "gnome") {

          gtk.cursorTheme.size = lib.mkForce config.program.dconf.cursorSize;

          dconf.settings = {
            "org/gnome/TextEditor" = {
              keybindings = "vim";
            };
            "org/gnome/desktop/background" = {
              picture-uri = config.program.dconf.pictureUri;
              picture-options = config.program.dconf.pictureOptions;
              picture-uri-dark = config.program.dconf.pictureUriDark;
              primary-color = config.program.dconf.primaryColor;
            };
            "org/gnome/desktop/interface" = {
              color-scheme = config.program.dconf.colorScheme;
              enable-hot-corners = config.program.dconf.enableHotCorners;
              scaling-factor = lib.hm.gvariant.mkUint32 1;
            };
            "org/gnome/desktop/input-sources" = {
              sources = [
                (lib.hm.gvariant.mkTuple [
                  "xkb"
                  "no"
                ])
                (lib.hm.gvariant.mkTuple [
                  "xkb"
                  "us"
                ])
              ];
            };
            "org/gnome/desktop/screensaver" = {
              picture-uri = config.program.dconf.screensaverPictureUri;
              primary-color = config.program.dconf.screensaverPrimaryColor;
              secondary-color = config.program.dconf.screensaverSecondaryColor;
            };
            "org/gnome/desktop/session" = {
              idle-delay = lib.hm.gvariant.mkUint32 0;
            };
            "org/gnome/desktop/wm/keybindings" = {
              close = [ "<Alt>q" ];
              move-to-workspace-1 = [ "<Shift><Super>1" ];
              move-to-workspace-2 = [ "<Shift><Super>2" ];
              move-to-workspace-3 = [ "<Shift><Super>3" ];
              move-to-workspace-4 = [ "<Shift><Super>4" ];
              move-to-workspace-5 = [ "<Shift><Super>5" ];
              switch-to-workspace-1 = [ "<Super>1" ];
              switch-to-workspace-2 = [ "<Super>2" ];
              switch-to-workspace-3 = [ "<Super>3" ];
              switch-to-workspace-4 = [ "<Super>4" ];
              switch-to-workspace-5 = [ "<Super>5" ];
              switch-to-workspace-left = [ ];
              switch-to-workspace-right = [ ];
              toggle-fullscreen = [ "<Super>g" ];
            };
            "org/gnome/desktop/wm/preferences" = {
              button-layout = ":minimize,maximize,close";
              focus-mode = "click";
              mouse-button-modifier = "<Super>";
              num-workspaces = 5;
              resize-with-right-button = true;
              workspace-names = [ "Main" ];
            };
            "org/gnome/mutter" = {
              center-new-windows = true;
              dynamic-workspaces = false;
              edge-tiling = true;
              num-workspaces = 5;
              workspaces-only-on-primary = true;
            };
            "org/gnome/desktop/peripherals/keyboard" = {
              numlock-state = true;
            };
            "org/gnome/settings-daemon/plugins/media-keys/custom-keybindings/custom0" = {
              binding = lib.mkDefault "<Super>Return";
              command = lib.mkDefault "kgx";
              name = lib.mkDefault "console";
            };
            "org/gnome/shell" = {
              disable-user-extensions = false;
              enabled-extensions = with pkgs.gnomeExtensions; [
                appindicator.extensionUuid
                caffeine.extensionUuid
                clipboard-indicator.extensionUuid
              ];
              favorite-apps = lib.mkDefault [
                "org.gnome.Console.desktop"
                "discord.desktop"
                "gimp.desktop"
                "org.gnome.Nautilus.desktop"
                "firefox-devedition.desktop"
                "chromium-browser.desktop"
                "idea-ultimate.desktop"
                "dbeaver.desktop"
                "slack.desktop"
                "code.desktop"
                "spotify.desktop"
                "zen.desktop"
              ];
            };
            "org/gnome/shell/app-switcher" = {
              current-workspace-only = false;
            };
            "org/gnome/shell/extensions/caffeine" = {
              enable-fullscreen = true;
              restore-state = true;
              show-indicator = true;
              show-notification = false;
              user-enabled = true;
            };
            "org/gnome/shell/extensions/clipboard-indicator" = {
              next-entry = [ ];
            };
            "org/gnome/shell/keybindings" = {
              switch-to-application-1 = [ ];
              switch-to-application-2 = [ ];
              switch-to-application-3 = [ ];
              switch-to-application-4 = [ ];
              switch-to-application-5 = [ ];
            };
            "system/locale" = {
              region = "en_US.UTF-8";
            };
            "org/gtk/gtk4/settings/file-chooser" = {
              show-hidden = true;
            };
            "org/gnome/nautilus/icon-view" = {
              default-zoom-level = "small-plus";
            };
          };

          # mutter replaces monitors.xml on every display change, so it can be
          # neither a home-manager link nor a bind-mounted persisted file.
          systemd.user = {
            paths.persist-monitors-xml = {
              Unit.Description = "Watch GNOME monitors.xml";
              Path.PathChanged = monitorsXml;
              Install.WantedBy = [ "default.target" ];
            };
            services.persist-monitors-xml = {
              Unit = {
                Description = "Persist GNOME monitors.xml";
                ConditionPathExists = monitorsXml;
              };
              Service = {
                Type = "oneshot";
                ExecStart = "${pkgs.coreutils}/bin/install -Dm644 ${monitorsXml} ${persistedMonitorsXml}";
              };
            };
          };

          home = {
            persistence."/persist/".directories = [ persistedMonitorsDir ];

            activation.restoreMonitorsXml = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
              if [ -f ${persistedMonitorsXml} ] && [ ! -e ${monitorsXml} ]; then
                run install -Dm644 ${persistedMonitorsXml} ${monitorsXml}
              fi
            '';

            file = builtins.listToAttrs (
              map (pkg: {
                name = ".config/autostart/" + pkg.pname + ".desktop";
                value =
                  if pkg ? desktopItem then
                    {
                      inherit (pkg.desktopItem) text;
                    }
                  else
                    {
                      source = pkg + "/share/applications/" + pkg.pname + ".desktop";
                    };
              }) autostartPrograms
            );

            packages = with pkgs; [
              gnomeExtensions.appindicator
              gnomeExtensions.caffeine
              gnomeExtensions.clipboard-indicator
            ];
          };
        })
      ];
    };
}
