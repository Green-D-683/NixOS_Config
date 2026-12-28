{
    self,
    lib,
    ...
}: let
    stable-fixes = [
        "logseq"
    ];
in
    final: prev: let
        pkgs = import self.inputs.stable-pkgs {
            system = final.stdenv.targetPlatform.system;
            config = {
                allowUnfree = true;
            };
        };
    in
        lib.genAttrs stable-fixes (name: pkgs.${name})
