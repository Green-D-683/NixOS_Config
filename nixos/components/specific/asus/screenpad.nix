{
    config,
    pkgs,
    lib,
    ...
}: {
    # Screenpad Display-Manager
    config = lib.mkIf (builtins.elem "screenpad" config.systemConfig.extraHardware) (let
        screenpadSetup = pkgs.writeScript "setup-screenpad" ''
            #!${pkgs.runtimeShell}
            ${pkgs.coreutils}/bin/echo "Setting up Screenpad" >&2
            ${pkgs.coreutils}/bin/chmod a+w "/sys/class/backlight/$1/bl_power"
            ${pkgs.coreutils}/bin/echo "Set backlight brightness permissions finished $?" >&2
            ${pkgs.coreutils}/bin/echo 4 > "/sys/class/backlight/$1/bl_power"
            ${pkgs.coreutils}/bin/echo "Turn off screenpad on boot finished $?" >&2
            exit 0
        '';
        screenpadSetupUdev = ''
            # turn the ScreenPad off at boot
            ACTION=="add", SUBSYSTEM=="backlight", KERNEL=="asus_screenpad", TAG+="systemd", ENV{SYSTEMD_WANTS}+="screenpad-setup@%k.service"
        '';
        screenpadSetupService = {
            description = "Screenpad Setup";
            unitConfig = {
                DefaultDependencies = false;
                IgnoreOnIsolate = true;
                RefuseManualStop = true;
                SurviveFinalKillSignal = true;
            };
            serviceConfig = {
                Type = "oneshot";
                RemainAfterExit = "yes";
                ExecStart = "${screenpadSetup} %i";
            };
            before = ["sysinit.target"];
            wants = ["systemd-udev-trigger.service"];
            after = ["systemd-udev-trigger.service"];
        };
    in {
        userConfig.hardwareSpecific.screenpad = true;

        services.xserver.displayManager.setupCommands = ''
            screenPadOff
        '';
        environment.systemPackages = with pkgs; [
            toggle-screenpad
        ];

        boot = {
            kernelModules = [
                "asus-nb-wmi"
            ];
            initrd = {
                systemd = {
                    storePaths = [screenpadSetup];
                    services."screenpad-setup@" = screenpadSetupService;
                };
                kernelModules = [
                    "asus-wmi"
                    "asus-nb-wmi"
                ];
                services.udev.rules = screenpadSetupUdev;
            };
        };
        services.udev.extraRules = screenpadSetupUdev;
        systemd.services = let
            screenpad-sleep = pkgs.writeScript "screenpad-sleep" ''
                #!${pkgs.bash}/bin/bash

                BRIGHTNESS_FILE=/sys/class/backlight/asus_screenpad/bl_power

                if [ ! -f $BRIGHTNESS_FILE ]; then
                    exit 0
                fi

                RUN_DIR="/var/run/screenpad-sleep"
                SAVE_FILE="$RUN_DIR"/brightness

                PATH="$PATH"

                RestoreBrightness() {
                    if [[ -f "$SAVE_FILE" ]]; then
                        BRIGHTNESS=$(cat "$SAVE_FILE")
                        rm "$SAVE_FILE"
                        echo "$BRIGHTNESS" > $BRIGHTNESS_FILE
                    fi
                }

                case "$1" in
                    hibernate)
                        mkdir -p "$RUN_DIR"
                        cat $BRIGHTNESS_FILE > $SAVE_FILE
                        exit $?
                        ;;
                    resume)
                        ${screenpadSetup} asus_screenpad
                        RestoreBrightness
                        exit 0
                        ;;
                    *)
                        exit 1
                esac
            '';
        in {
            "screenpad-setup@" = screenpadSetupService;
            screenpad-resume = {
                description = "Screenpad hibernate resume actions";
                serviceConfig = {
                    Type = "oneshot";
                    ExecStart = "${screenpad-sleep} 'resume'";
                };
                after = ["systemd-suspend.service" "systemd-suspend-then-hibernate.service" "systemd-hibernate.service"];
                requiredBy = ["systemd-suspend.service" "systemd-suspend-then-hibernate.service" "systemd-hibernate.service"];
            };
            screenpad-suspend-then-hibernate = {
                description = "Screenpad hibernate actions";
                serviceConfig = {
                    Type = "oneshot";
                    ExecStart = "${screenpad-sleep} 'hibernate'";
                };
                before = ["systemd-suspend.service" "systemd-suspend-then-hibernate.service" "systemd-hibernate.service"];
                requiredBy = ["systemd-suspend.service" "systemd-suspend-then-hibernate.service" "systemd-hibernate.service"];
            };
            "systemd-backlight@backlight:asus_screenpad".enable = false;
        };
    });
}
