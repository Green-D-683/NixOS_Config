{
    config,
    pkgs,
    lib,
    ...
}: {
    config = lib.mkIf (builtins.elem "firefox" config.userModule.modulePrograms) {
        programs.firefox = {
            enable = true;
            package = pkgs.firefox;
            nativeMessagingHosts = [
                pkgs.kdePackages.plasma-browser-integration
                pkgs.firefoxpwa
            ];
        };
    };
}
