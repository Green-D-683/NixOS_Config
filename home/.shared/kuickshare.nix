{
    config,
    pkgs,
    lib,
    ...
}: {
    options.programs.kuickshare = {
        enable = lib.mkOption {
            type = lib.types.bool;
            description = "Enable Configuration for kuickshare";
            default = builtins.elem "kuickshare" config.userModule.modulePrograms;
        };
        settings = lib.mkOption {
            type = lib.types.attrsOf lib.types.anything;
            default = {};
            description = ''
                Settings for kuickshare.

                Default:
                ```
                {
                  "device_name": UnknownDevice,
                  "download_dir": "~/Downloads/QuickShare",
                  "static_port": 49999,
                  "visible": true,
                  "hide_when_dnd": true,
                  "history_enabled": true,
                  "history_keep_days": 30,
                  "hide_history_filters": false,
                  "tray_icon": true,
                  "dolphin_integration": true,
                  "trusted_devices": true,
                  "wifi_upgrade": true,
                  "wifi_auto_join": true,
                  "allowed_reset_v1": true
                }
                ```
            '';
        };
        autostart = lib.mkEnableOption "autostart for kuickshare";
    };

    config = lib.mkIf config.programs.kuickshare.enable {
        # Default Settings
        programs.kuickshare.settings = lib.mapAttrsRecursive (_: lib.mkDefault) {
            device_name = "UnknownDevice";
            download_dir = "${config.home.homeDirectory}/Downloads/QuickShare";
            static_port = 49999;
            visible = true;
            hide_when_dnd = true;
            history_enabled = true;
            history_keep_days = 30;
            hide_history_filters = false;
            tray_icon = true;
            dolphin_integration = true;
            trusted_devices = true;
            wifi_upgrade = true;
            wifi_auto_join = true;
            allowed_reset_v1 = true;
        };

        home.packages = [pkgs.kdePackages.kuickshare];
        xdg.configFile."kuickshare/settings.json" = {
            enable = true;
            source = pkgs.writers.writeJSON "kuickshare-settings.json" config.programs.kuickshare.settings;
            force = true;
        };

        xdg.autostart.applications = lib.mkIf (config.programs.kuickshare.autostart) {
            kuickshare = {
                id = "io.github.the_beper.KuickShare";
                args = ["--background"];
                package = pkgs.kdePackages.kuickshare;
            };
        };
    };
}
