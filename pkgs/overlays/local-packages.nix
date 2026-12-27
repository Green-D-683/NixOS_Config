{
    self,
    system,
    lib,
    ...
}: final: prev: let
    package = name: {
        ${name} = final.callPackage "${self.outPath}/pkgs/derivations/contained/${name}" {
            inherit lib;
        };
    };
in
    self.lib.attrListMerge (builtins.map package (self.lib.getSubDirNames "${self.outPath}/pkgs/derivations/contained"))
