{ inputs, ... }:
{
  flake.nixosModules.programs-flake-updater =
    { config, ... }:
    {
      imports = [ inputs.flake-updater.nixosModules.default ];

      services.flake-updater = {
        inherit (config.environment.desktop) enable;
        settings.checkout = "/home/dev/Sources/nixhnikt";
      };
    };

  flake.homeModules.programs-flake-updater =
    { lib, osConfig, ... }:
    {
      home.persistence."/persist/" = lib.mkIf osConfig.services.flake-updater.enable {
        directories = [ ".local/state/flake-updater" ];
      };
    };
}
