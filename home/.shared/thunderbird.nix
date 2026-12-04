{
    config,
    pkgs,
    lib,
    ...
}: {
    config = lib.mkIf config.programs.thunderbird.enable {
        programs.thunderbird = {
            languagePacks = ["en-GB"];
            settings = {
                "spellchecker.dictionary" = "en-GB";
                "browser.policies.runOncePerModification.requestedLocales" = ["en-GB"];
                "intl.locale.requested" = "en-GB";
            };
        };

        systemd.user = {
            services = {
                thunderbird-sync = {
                    Unit = {
                        Description = "Run Thunderbird headless to sync mail";
                        After = ["network-wait-online.service"];
                        Requires = ["network-wait-online.service"];
                    };
                    Service = {
                        Type = "simple";
                        ExecStart = "${pkgs.coreutils}/bin/timeout 30 ${pkgs.thunderbird}/bin/thunderbird --headless";
                        ExecStartPre = "${pkgs.coreutils}/bin/sleep 10";
                    };
                };
            };
            timers = {
                thunderbird-sync = {
                    Unit = {
                        Description = "Run Thunderbird headless on a timer to sync mail";
                    };
                    Timer = {
                        OnCalendar = "hourly";
                        Unit = "thunderbird-sync.service";
                        Persistent = true;
                    };
                    Install = {
                        WantedBy = ["network-dependent.target"];
                    };
                };
            };
        };
    };
}
