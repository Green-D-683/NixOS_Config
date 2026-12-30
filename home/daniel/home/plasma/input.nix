{
    config,
    lib,
    ...
}: {
    config = {
        programs.plasma.input = {
            keyboard = {
                numlockOnStartup = "unchanged";
                options = [
                    "terminate:ctrl_alt_bksp"
                    "compose:ins"
                    "compose:ralt"
                ];
            };

            touchpads = [
                # Add all devices touchpads here, entries not connected to the device should be ignored by kwin
                # UX535 Touchpad
                {
                    name = "GDX1515:00 27C6:01F4 Touchpad";
                    vendorId = "27c8";
                    productId = "01f4";
                    pointerSpeed = 0;
                    scrollSpeed = 5;
                }
                {
                    name = "Bluetooth 5.0 Keyboard";
                    vendorId = "04f3";
                    productId = "7021";
                }
            ];

            mice = [
                {
                    name = "Logitech MX Master 3S";
                    vendorId = "046d";
                    productId = "b034";
                    acceleration = 0.4;
                }
                {
                    name = "Logitech USB Receiver Mouse";
                    vendorId = "046d";
                    productId = "c548";
                    acceleration = 0.0;
                }
                # Touchpad alternate modes
                {
                    name = "GDX1515:00 27C6:01F4 Mouse";
                    vendorId = "27c8";
                    productId = "01f4";
                    enable = false;
                }
            ];
        };

        programs.plasma.configFile.kcminputrc = {
            "Libinput/Defaults/Touchpad" = {
                Enabled = true;
                DisableWhileTyping = false;
                NaturalScroll = true;
                TapToClick = true;
                MiddleButtonEmulation = true;
                PointerAccelerationProfile = 1; # "default";
                RightClickMethod = 1; # "bottomRight";
                ScrollMethod = 1; # "twoFingers";
                TapAndDrag = true;
                LmrTapButtonMap = 0; # TwoFingerTap = "rightClick";
                LeftHanded = false;
            };
            "Libinput/Defaults/Mice" = {
                Enabled = true;
                NaturalScroll = false;
                MiddleButtonEmulation = true;
                LeftHanded = false;
                PointerAccelerationProfile = 1;
                ScrollMethod = 0;
            };
            "ButtonRebinds/Mouse" = {
                # Use Extra Mouse buttons for desktop switching
                ExtraButton1 = "Key,Meta+Ctrl+Right";
                ExtraButton2 = "Key,Meta+Ctrl+Left";
                ExtraButton3 = "Key,Control";
            };
            # Touchscreens
            "Libinput/1267/11761/ELAN9008:00 04F3:2DF1" = {
                Enabled = true;
                OutputName = "eDP-1";
            };
            "Libinput/10182/500/GDX1515:00 27C6:01F4" = {
                # Screenpad - need to get working
                Enabled = false;
                OutputName = "HDMI-A-2";
            };
        };
    };
}
