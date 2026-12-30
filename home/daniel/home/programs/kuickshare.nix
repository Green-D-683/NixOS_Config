{
    config,
    pkgs,
    lib,
    ...
}: {
    config = lib.mkIf (builtins.elem "kuickshare" config.userModule.modulePrograms) {
        programs.kuickshare = {
            enable = true;
            autostart = true;
        };
    };
}
