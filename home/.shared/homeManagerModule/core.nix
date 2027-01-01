{
    lib,
    config,
    pkgs,
    ...
}: {
    ## Use this to pass extra arguments to home-manager
    options = let
        mkOption = lib.mkOption;
        types = lib.types;
    in {
        args = mkOption {
            type = types.submodule {
                options = {
                    cfg = mkOption {
                        type = with types;
                            attrTag {
                                nixos = mkOption {
                                    type = lib.userCfg.userConfig;
                                };
                                hm = mkOption {
                                    type = lib.userCfg.userModule config.home.username;
                                };
                            };
                    };
                    system = mkOption {
                        type = types.str;
                        default = "x86_64-linux";
                    };
                    flake = mkOption {
                        type = types.attrs;
                    };
                    isNixOS = lib.mkOption {
                        type = types.bool;
                        default = false;
                    };
                    isNixOnDroid = lib.mkOption {
                        type = types.bool;
                        default = false;
                    };
                    host = lib.mkOption {
                        type = types.str;
                        default =
                            if (config.isNixOS) then
                                config.args.cfg.nixos.host
                            else
                                "default";
                        description = "hostname for host-specific configuration";
                    };
                };
            };
            default = {};
        };
        userModule = mkOption {
            type = lib.userModule "default";
            description = "User-Specific Configuration passed from NixOS";
            visible = false;
        };
        isNixOS = lib.mkOption {
            type = types.bool;
            visible = false;
            default = config.args.isNixOS;
        };
        isNixOnDroid = lib.mkOption {
            type = types.bool;
            visible = false;
            default = config.args.isNixOnDroid;
        };
        progListDir = lib.mkOption {
            type = types.path;
            visible = false;
        };
    };

    config = let
        packageLists = lib.attrMergeRec.attrListMerge (builtins.map (x: (import "${config.progListDir}/${x}.nix" {inherit pkgs;})) config.userModule.install-lists);
    in {
        programs = {
            plasma = {
                enable = true;
                immutableByDefault = true;
            };
            home-manager = {
                enable = true;
            };
        };

        userModule = let
            cfg = config.args.cfg;
        in
            # Make Usermodule values default priority so that defaults can be overridden by users
            lib.mapAttrsRecursive (_: v: lib.mkDefault v) (
                lib.attrMergeRec.mergeAttrsRecComb (
                    if config.isNixOS then
                        (lib.getUser config.home.username cfg.nixos)
                    else
                        cfg.hm
                ) {modulePrograms = packageLists.programs;}
            );

        home = {
            packages = (packageLists.packages) ++ (with pkgs; [home-manager nil]) ++ (lib.optionals (pkgs.stdenv.hostPlatform.system == "x86_64-linux") [pkgs.steam-run]) ++ (lib.optional (config.isNixOS == false) pkgs.btop);
            sessionVariables = {
                "EDITOR" = lib.mkDefault "${pkgs.nano}/bin/nano";
            };
        };

        systemd.user.startServices = "sd-switch";

        programs.bash.bashrcExtra = lib.mkMerge [
            (lib.mkIf (config.isNixOnDroid) ''
                export DNSHACK_RESOLVER_CMD="${pkgs.dnshack}/bin/dnshackresolver
                export LD_PRELOAD="${pkgs.dnshack}/lib/libdnshackbridge.so
            '')
        ];
    };
}
