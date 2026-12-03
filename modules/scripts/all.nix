_: {
  flake.homeModules.scripts =
    { pkgs, ... }:
    let
      gen-ssh-key = pkgs.callPackage ./_gen-ssh-key.nix { inherit pkgs; };
      get-all-repos = pkgs.callPackage ./_get-all-repos.nix { inherit pkgs; };
      qr-code-gen = pkgs.callPackage ./_qr-code-gen.nix { inherit pkgs; };
      system-check = pkgs.callPackage ./_system-check.nix { inherit pkgs; };
      debug-report = pkgs.callPackage ./_debug-report.nix { inherit pkgs; };
    in
    {
      home.packages = [
        gen-ssh-key # generate ssh key and add it to the system
        get-all-repos # script to get all repositories
        qr-code-gen # script to generate QR codes
        system-check
        debug-report # collect system and GNOME debug info into a shareable report
      ]
      ++ (pkgs.sxm.scripts or [ ]);
    };
}
