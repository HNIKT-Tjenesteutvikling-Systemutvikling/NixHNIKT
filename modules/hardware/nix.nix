_: {
  flake.nixosModules.hardware-nix =
    {
      inputs,
      config,
      lib,
      ...
    }:
    {
      nix = {
        registry = lib.mapAttrs (_: value: { flake = value; }) inputs;
        settings = {
          nix-path = lib.mapAttrsToList (key: value: "${key}=${value.to.path}") config.nix.registry;
          experimental-features = [
            "nix-command"
            "flakes"
          ];
          auto-optimise-store = true;
        };
        gc = {
          automatic = true;
          dates = "Mon *-*-* 11:00:00";
          options = "--delete-older-than 4d";
        };
      };
    };
}
