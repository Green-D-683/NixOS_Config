{
    config,
    pkgs,
    lib,
    ...
}: {
    config = lib.mkIf (builtins.elem "firefox" config.userModule.modulePrograms) {
        programs.firefox = {
            # ! Declared by shared module
            # enable = true;
            # package = pkgs.firefox;
            # nativeMessagingHosts = [
            #     pkgs.kdePackages.plasma-browser-integration
            #     pkgs.firefoxpwa
            # ];
        };
    };
}
