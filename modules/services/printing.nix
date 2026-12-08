_: {
  flake.nixosModules.services-printing =
    { config, lib, ... }:
    with lib;
    let
      cfg = config.service.printing;
    in
    {
      options.service.printing = {
        enable = mkOption {
          type = types.bool;
          default = false;
          description = "Enable printing service";
        };
      };

      config = mkIf cfg.enable {
        services.avahi = {
          enable = true;
          nssmdns4 = true;
          openFirewall = true;
          settings.publish = {
            disable-publishing = false;
            disable-user-service-publishing = false;
            publish-addresses = true;
          };
        };
        services.printing = {
          enable = true;
          listenAddresses = [ "*:631" ];
          allowFrom = [ "all" ];
          browsing = true;
          defaultShared = true;
          openFirewall = true;
          browsedConf = ''
            BrowseDNSSDSubTypes _cups,_print
            BrowseLocalProtocols all
            BrowseRemoteProtocols all
            CreateIPPPrinterQueues All

            BrowseProtocols all
          '';
        };
      };
    };
}
