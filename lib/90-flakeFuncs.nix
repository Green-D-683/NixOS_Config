{
    self,
    lib,
    ...
}: let
    flakeHelpers = rec {
        # Construct pkgs
        pkgsForSys = system:
            import self.inputs.nixpkgs {
                system = system;
                overlays = [self.overlay];
                config = {
                    allowBroken = true;
                    allowUnfree = true;
                    permittedInsecurePackages = [
                        "qtwebkit-5.212.0-alpha4"
                        "electron-38.8.4"
                        "electron-39.8.10"
                        "ventoy-1.1.18"
                    ];
                    nvidia.acceptLicense = true;
                };
            };

        # Abstraction over NixOS System
        # - platform - architecture/os string
        # - name - Flake Output Name
        # - configModule - flake nixosModule output
        # - hm-host - host enumeration passed to home-manager configurations
        # - extraModules - extra nixosModules to import, added to support nixos-hardware
        nixosSystemAttr = spec: let
            system = spec.platform;
            modules = with self;
                (
                    [
                        {
                            userConfig.host =
                                if (spec ? "hm-host") then
                                    spec.hm-host
                                else
                                    "default";
                            # Used for targeting flake rebuilds
                            environment.sessionVariables.NIXOS_SYSTEM_NAME = spec.name;
                        }
                        nixosModules.default
                    ]
                    ++ (with inputs; [
                        home-manager.nixosModules.home-manager
                        sops-nix.nixosModules.sops
                    ])
                    ++ (lib.optional (spec ? "configModule") nixosModules.${spec.configModule})
                )
                ++ spec.extraModules;
        in {
            ${spec.name} = lib.nixosSystem rec {
                inherit system lib modules;
                pkgs = pkgsForSys system;
                specialArgs = {inherit self;};
            };
        };

        # Generate Flake Outputs from System Specs
        nixosSystemAttrs = systems: lib.attrListMerge (lib.lists.map nixosSystemAttr systems);
        nixosImageAttrs = images: lib.attrsets.concatMapAttrs (name: system: {${name} = system.config.system.build.sdImage;}) (nixosSystemAttrs images);
        nixosInstallerAttrs = systems: lib.attrsets.concatMapAttrs (name: system: {${name} = system.config.system.build.isoImage;}) (nixosSystemAttrs systems);

        # Find Modules to Export - scan from a path prefix
        findNixOSModules = dir:
            lib.attrListMerge (
                lib.lists.map (dir: {
                    ${lib.dirOps.getParentName dir} = (
                        {...}: {
                            imports = lib.getDirRec dir;
                        }
                    );
                }) (lib.dirOps.findDirRec "nixosModule" dir)
            );

        findHomeManagerModules = dir:
            lib.attrListMerge (
                lib.lists.map (dir: {
                    ${lib.strings.removePrefix "." (lib.dirOps.getParentName dir)} = (
                        {...}: {
                            imports = lib.getDirRec dir;
                        }
                    );
                }) (lib.dirOps.findDirRecAll "homeManagerModule" dir)
            );

        # Find NixOS Systems defined by a host.nix file
        # - This should take in an attrSet optionally containing self, and output a spec attrSet
        findNixOSSystems = dir: (
            builtins.map (systemDir: import "${systemDir.dir}/host.nix" {inherit self;} // {configModule = systemDir.name;})
            (builtins.map (file: {name = lib.dirOps.getParentName file; dir = lib.dirOps.getParent file;}) (lib.findFileRec "host.nix" dir))
        );

        # Construct Images based on the above
        findNixOSImages = dir: (
            let
                systems = findNixOSSystems dir;
                getArch = platform: builtins.head (lib.strings.splitString "-" platform);
            in
                builtins.map (
                    spec:
                        lib.mergeAttrsRecComb spec {
                            extraModules = [
                                "${self.inputs.nixpkgs}/nixos/modules/installer/sd-card/sd-image-${getArch spec.platform}.nix"
                                ({...}: {sdImage.compressImage = false;})
                            ];
                        }
                )
                systems
        );

        # Host Spec for an ISO Image
        nixOSIsoSpec = {
            platform,
            isoModule,
        }: {
            name = platform;
            inherit platform;
            extraModules = [
                "${self.inputs.nixpkgs}/nixos/modules/installer/cd-dvd/installation-cd-base.nix"
                isoModule
            ];
            configModule = null; # ISO specific basic config - single user, minimal packages
        };

        buildNixOSSystems = dir: nixosSystemAttrs (findNixOSSystems dir);

        buildNixOSImages = dir: nixosImageAttrs (findNixOSImages dir);

        buildNixOSInstallers = isoModule: platforms:
            nixosInstallerAttrs (
                lib.lists.map
                (platform: nixOSIsoSpec {inherit platform isoModule;})
                platforms
            );
    };
in
    {
        inherit flakeHelpers;
    }
    // flakeHelpers
