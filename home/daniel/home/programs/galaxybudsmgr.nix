{
    config,
    lib,
    pkgs,
    ...
}: {
    config = lib.mkIf config.userModule.gui {
        home.packages = [pkgs.galaxy-buds-client];
        xdg.autostart.applications.galaxy-buds-client = {
            id = "GalaxyBudsClient";
            args = ["/StartMinimized"];
        };
    };
}
