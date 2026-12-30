{
    config,
    pkgs,
    lib,
    ...
}: let
    userModuleValue = config.userModule.wallpaper;
    defaultValue =
        if
            (builtins.pathExists "${pkgs.resources}/share/resources/backgrounds/${config.home.username}/${config.args.host}.png")
        then
            "${pkgs.resources}/share/resources/backgrounds/${config.home.username}/${config.args.host}.png"
        else if
            (builtins.pathExists "${pkgs.resources}/share/resources/backgrounds/${config.home.username}/default.png")
        then
            "${pkgs.resources}/share/resources/backgrounds/${config.home.username}/default.png"
        else if
            (builtins.pathExists "${pkgs.resources}/share/resources/backgrounds/${config.args.host}.png")
        then
            "${pkgs.resources}/share/resources/backgrounds/${config.args.host}.png"
        else
            "${pkgs.resources}/share/resources/backgrounds/default.png";
in {
    config = lib.mkIf (config.userModule.gui) {
        programs.plasma.workspace = {
            wallpaper =
                if (userModuleValue == "unset") then
                    null
                else if (isNull userModuleValue) then
                    if (builtins.pathExists defaultValue) then
                        defaultValue
                    else
                        null
                else
                    userModuleValue;
            wallpaperFillMode = "preserveAspectCrop";
        };
    };
}
