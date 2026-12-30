{
    config,
    lib,
    ...
}: let
    pixel_arrangements = {
        ux535 = "vbgr";
    };
in {
    config.programs.plasma = {
        workspace = {
            enableMiddleClickPaste = false;
            clickItemTo = "select";
            colorScheme = "BreezeDark";
            theme = "breeze-dark";
            iconTheme = "breeze-dark";
            cursor = {
                theme = "breeze_cursors";
                size = 18;
                taskManagerFeedback = true;
            };
        };
        fonts = lib.mapAttrs (_: val:
            lib.mergeAttrsRecComb {
                styleStrategy.antialiasing = "prefer";
            }
            val) {
            general = {
                family = "Noto Sans";
                pointSize = 10;
            };
            fixedWidth = {
                family = "Hack";
                pointSize = 10;
            };
            small = {
                family = "Noto Sans";
                pointSize = 8;
            };
            toolbar = {
                family = "Noto Sans";
                pointSize = 10;
            };
            menu = {
                family = "Noto Sans";
                pointSize = 10;
            };
            windowTitle = {
                family = "Noto Sans";
                pointSize = 10;
                weight = "bold";
            };
        };
        configFile.kdeglobals.General = {
            XftAntialias = true;
            XftHintStyle = "hintfull";
            XftSubPixel =
                if (pixel_arrangements ? config.args.host) then
                    pixel_arrangements.${config.args.host}
                else
                    "none";
            AccentColor = "0,85,0";
        };
    };
}
