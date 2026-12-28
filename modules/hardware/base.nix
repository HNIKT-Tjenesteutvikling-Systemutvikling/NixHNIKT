_: {
  flake.nixosModules.hardware-base =
    {
      config,
      pkgs,
      lib,
      ...
    }:
    {
      hardware = {
        cpu.intel.updateMicrocode = lib.mkDefault config.hardware.enableRedistributableFirmware;
        enableAllFirmware = true;
      };
      nixpkgs = {
        # Enable proprietary software
        config = {
          allowUnfree = true;
          nvidia.acceptLicense = true;
          permittedInsecurePackages = [
            # "python-2.7.18.6"
            # "libxml2-2.13.8"
            # build-time-only dep of vue-language-server (code-wrapped PATH)
            "pnpm-10.34.0"
          ];
        };
        overlays = [
          (_: prev: {
            # The 2023 tarball declares a more precise Python package version.
            mimeo = prev.mimeo.overridePythonAttrs (_: {
              version = "2023.4.10.20.9.37";
            });

            npm-lockfile-fix = prev.npm-lockfile-fix.overridePythonAttrs (old: {
              postPatch = (old.postPatch or "") + ''
                substituteInPlace setup.py --replace-fail 'version="0.1.0"' 'version="${old.version}"'
              '';
            });

            pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
              (pyFinal: pyPrev: {
                # Solaar's hid-parser 0.1.0 requires flit_core >=3.2,<4.
                hid-parser = pyPrev.hid-parser.override { flit-core = pyFinal.flit-core_3; };
              })
            ];
          })
        ];
        hostPlatform = lib.mkDefault "x86_64-linux";
      };

      powerManagement.powertop.enable = false;

      services = {
        hardware.bolt.enable = false; # Thunderbolt, a userspace daemon to enable security levels for Thunderbolt 3 on GNU/Linux.
        thermald.enable = false;
        power-profiles-daemon.enable = lib.mkIf (
          config.environment.desktop.windowManager == "gnome"
        ) false; # Disable GNOMEs power management
        system76-scheduler.settings.cfsProfiles.enable = false; # Better scheduling for CPU cycles - thanks System76!!!
        tlp = {
          enable = true; # Enable TLP (better than gnomes internal power manager)
          settings = {
            CPU_BOOST_ON_AC = 1;
            CPU_BOOST_ON_BAT = 1;
            CPU_HWP_DYN_BOOST_ON_AC = 1;
            CPU_HWP_DYN_BOOST_ON_BAT = 1;
            CPU_SCALING_GOVERNOR_ON_AC = "performance";
            CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
            CPU_ENERGY_PERF_POLICY_ON_AC = "performance";
            CPU_ENERGY_PERF_POLICY_ON_BAT = "balance_power";
            PLATFORM_PROFILE_ON_AC = "performance";
            PLATFORM_PROFILE_ON_BAT = "balanced";
            START_CHARGE_THRESH_BAT0 = 75;
            STOP_CHARGE_THRESH_BAT0 = 81;
          };
        };
      };

      users = {
        defaultUserShell = pkgs.fish;
        mutableUsers = false;
        users.root.initialHashedPassword = "$7$CU..../....jz9t1QKqQ.jT18.JftZ7E1$yLl5PDBaJCHdzx5YdI5IVAhmy7T6vUB063yjt/vpQn2";
      };
    };
}
