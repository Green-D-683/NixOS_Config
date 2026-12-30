{
    self,
    config,
    pkgs,
    lib,
    ...
}: let
    users = lib.getSubDirNames ./.;
    enableSops = config.systemConfig.sops.enable;
    getUserConfigs = builtins.map (name: ./. + "/${name}/${name}.nix") users;
in {
    imports = getUserConfigs;

    options = {
        userConfig = {
            users = lib.mkOption {
                type = lib.types.listOf (lib.types.enum lib.availableUsers);
            };
        };
    };

    config = {
        home-manager = {
            useGlobalPkgs = true;
            useUserPackages = false;
            users = lib.mkMerge (builtins.map (name: let
                    cfg = config.userConfig;
                in {
                    ${name} =
                        import "${(lib.getUser name cfg).moduleDir}/${name}/home/default.nix" {withSecrets = true;};
                })
                config.userConfig.users);
            sharedModules = [
                {
                    config.args = {
                        cfg.nixos = config.userConfig;
                        system = pkgs.stdenv.hostPlatform.system;
                        flake = self;
                        isNixOS = true;
                    };
                }
                self.homeManagerModules.shared
            ];
            backupFileExtension = "backup";
            extraSpecialArgs = {inherit lib pkgs;};
        };

        userConfig.users = lib.mkDefault (lib.lists.filter (u: u != "default") (builtins.attrNames config.userConfig.userModules));

        users = {
            mutableUsers = true;
            groups = lib.mkMerge ([
                    {
                        users = {
                            name = "users";
                            members = config.userConfig.users;
                        };
                    }
                ]
                ++ (lib.lists.map (u: {${u} = {};}) config.userConfig.users)); # these two lines temporary until https://github.com/NixOS/nixpkgs/pull/199705 merged
            users = lib.mkMerge (lib.lists.map (u: {${u} = {group = u; homeMode = "750";};}) config.userConfig.users);
        };

        systemd.services.user-sleep-bridge = {
            description = "Bridge system suspend to user instance";
            wantedBy = ["suspend.target" "suspend-then-hibernate.target" "hibernate.target"];
            after = ["suspend.target" "suspend-then-hibernate.target" "hibernate.target"];
            serviceConfig = {
                Type = "oneshot";
                # Replace 'your-username' with your actual username
                ExecStart = "${pkgs.writeShellScript "bridge-user-sleep" (lib.strings.concatMapStringsSep "\n" (user: "/run/current-system/sw/bin/systemctl --user --machine=${user}@ start sleep.target") config.userConfig.users)}";
            };
        };

        sops.secrets = lib.mkIf enableSops (
            lib.mkMerge (
                let
                    cfg = config.userConfig;
                in
                    builtins.map (name: let
                        ucfg = lib.getUser name cfg;
                    in {
                        "${name}-user-key" = {
                            sopsFile = ucfg.sopsKey;
                            path = "/home/${name}/.sops_key.txt";
                            format = "binary";
                            owner = config.users.users.${name}.name;
                            group = config.users.users.${name}.group;
                            mode = "0440";
                        };
                    })
                    cfg.users
            )
        );
    };
}
