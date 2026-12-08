_: {
  flake.nixosModules.services-cosmic =
    {
      config,
      lib,
      ...
    }:
    {
      config = lib.mkIf (config.environment.desktop.windowManager == "cosmic") {
        services = {
          desktopManager.cosmic.enable = true;
          displayManager.cosmic-greeter.enable = true;
          tlp.pd.enable = true;
        };
        # COSMIC enables system76-power by default; it conflicts with TLP
        hardware.system76.power-daemon.enable = false;
        environment.persistence."/persist".users.dev = {
          directories = [
            ".config/cosmic"
            ".local/state/cosmic"
            ".local/state/cosmic-comp"
          ];
          files = [ ".config/cosmic-initial-setup-done" ];
        };
      };
    };
}
