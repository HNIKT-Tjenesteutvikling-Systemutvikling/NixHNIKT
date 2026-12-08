_: {
  flake.nixosModules.config =
    {
      lib,
      ...
    }:
    {
      options.environment.desktop = {
        enable = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable desktop environment";
        };
        windowManager = lib.mkOption {
          type = lib.types.nullOr (
            lib.types.enum [
              "hyprland"
              "cosmic"
              "gnome"
              "kde"
            ]
          );
          default = "cosmic";
          description = "Set what window manager to use.";
        };
        develop = lib.mkOption {
          type = lib.types.bool;
          default = true;
          description = "Enable Development toolchain";
        };
        graphics = lib.mkOption {
          type = lib.types.nullOr (
            lib.types.enum [
              "intel"
              "nvidia"
            ]
          );
          default = "intel";
          description = "Set hardware graphics card.";
        };
      };
    };
}
