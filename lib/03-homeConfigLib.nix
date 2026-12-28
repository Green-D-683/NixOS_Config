{
    lib,
    self,
    ...
}: let
    userCfg = rec {
        getUser = (
            user: userConfig:
                if userConfig.userModules ? ${user} then
                    userConfig.userModules.${user}
                else
                    userConfig.userModules."default"
        );

        userModulesDir = "${self.outPath}/home";

        userModulesDirs = lib.userModulesDirs or []; # default if undefined

        availableUsers = lib.unique (lib.lists.flatten (builtins.map lib.getSubDirNames ([userModulesDir] ++ userModulesDirs)));

        userModule = uname: let
            types = lib.types;
            mkOption = lib.mkOption;
            mkEnableOption = lib.mkEnableOption;
        in (types.submodule {
            options = {
                install-lists = mkOption {
                    type = with types; listOf (enum (self.packageListNames));
                    default = [];
                    description = "This config includes several pre-defined lists of packages to be able to be installed. Select those desired for this user from here.";
                };
                gui = mkEnableOption "GUI Package Configuration";
                moduleDir = mkOption {
                    type = lib.types.path;
                    default = userModulesDir;
                    description = "Directory containing the user's configuration options - must be set to not use the default";
                };
                sopsKey = mkOption {
                    type = lib.types.path;
                    default = "${self.outPath}/sops/system/user-${uname}-key.txt";
                    description = "Key for the user's home sops secrets";
                };
                enableSops = mkOption {
                    type = lib.types.bool;
                    default = true;
                    description = "Enable SOPS for this User";
                };
                modulePrograms = mkOption {
                    type = lib.types.listOf lib.types.str;
                    default = [];
                    description = "Programs to enable the modules and associated configuration for";
                };
                wallpaper = mkOption {
                    type = with lib.types; nullOr (oneOf [path (enum ["unset"])]);
                    default = null;
                    description = "Wallpaper to set for the user";
                };
            };
        });

        userModules = lib.types.submodule {options = lib.attrListMerge (builtins.map (user: {${user} = lib.mkOption {type = userModule user; description = "Configuration for user '${user}'";};}) (availableUsers ++ ["default"]));};

        userConfig = let
            types = lib.types;
            mkOption = lib.mkOption;
            mkEnableOption = lib.mkEnableOption;
        in
            lib.types.submodule {
                options = {
                    users = mkOption {
                        default = ["daniel"];
                        type = with types; listOf (enum []);
                        description = "The users to include for the device";
                    };

                    hardwareSpecific = {
                        screenpad = mkEnableOption "Enable Screenpad-specific configuration for the user";
                    };

                    isNixOS = mkOption {
                        visible = false;
                        type = types.bool;
                        default = true;
                    };

                    userModules = mkOption {
                        type = userModules;
                        default = {
                            "default" = {};
                        };
                    };

                    host = lib.mkOption {
                        type = types.str;
                        default = "default";
                        description = "hostname for host-specific configuration";
                    };
                };
            };
    };
in
    {
        inherit userCfg;
    }
    // userCfg
