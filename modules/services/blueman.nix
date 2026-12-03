_: {
  flake.nixosModules.services-blueman = {
    services = {
      blueman.enable = true;
    };

    systemd.services = {
      usb-power-management = {
        description = "Enable USB power management";
        wantedBy = [ "multi-user.target" ];
        serviceConfig = {
          Type = "oneshot";
        };
        unitConfig.RequiresMountsFor = [ "/sys" ];
        script = ''
          echo -1 > /sys/module/usbcore/parameters/autosuspend
        '';
      };
    };
  };
}
