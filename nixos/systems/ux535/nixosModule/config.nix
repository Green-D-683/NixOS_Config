{
    config,
    pkgs,
    lib,
    ...
}: {
    config = {
        systemConfig = {
            laptop = true;
            graphicalEnv = true;
            gpu = "nvidia";
            extraHardware = [
                "thunderbolt"
                "screenpad"
            ];
            hostname = "UnknownDevice";
            swapSize = 32;
            virtualisationTools = [
                "docker"
                # "waydroid"
                # "virtualbox"
                "distrobox"
            ];
            niceties = {
                enableEmojiFont = true;
                enableFlatpak = true;
            };
        };
        userConfig = {
            users = [
                "daniel"
                "ffion"
            ];

            userModules = {
                daniel = {
                    install-lists = [
                        "core_utils"
                        "cad"
                        "ciccu"
                        "core_gui"
                        "devkit"
                        "gaming"
                        "general"
                        "eden"
                    ];
                    gui = true;
                };
                ffion = {
                    install-lists = [
                        "core_gui"
                        "core_utils"
                        "general"
                    ];
                    gui = true;
                };
            };

            hardwareSpecific.screenpad = true;
        };

        hardware = {
            asus.battery = {
                chargeUpto = 90;
                enableChargeUptoScript = true;
            };
        };

        services.udev.extraRules = ''
            ACTION=="add", SUBSYSTEM=="graphics", KERNEL=="fb1", TAG+="systemd", ENV{SYSTEMD_WANTS}+="con2fbmap-setup.service"
        '';

        # Bind TTY4 to external displays
        systemd.services.con2fbmap-setup = {
            description = "Map TTY4 to External Monitor Framebuffer";
            unitConfig.ConditionPathExists = "/dev/fb1";
            serviceConfig = {
                Type = "oneshot";
                ExecStart = "${pkgs.fbset}/bin/con2fbmap 4 1";
            };
            restartIfChanged = false;
        };

        # Temporary test - fix HDR on ux535 internal display
        boot.extraModulePackages = with config.boot.kernelPackages; [
            i915-patched
        ];
    };
}
