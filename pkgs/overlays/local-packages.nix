{
    self,
    lib,
    ...
}: final: prev:
lib.genAttrs' (self.lib.getSubDirNamesAll "${self.outPath}/pkgs/derivations/contained") (name: {
    name = lib.removePrefix "." name;
    value =
        final.callPackage "${self.outPath}/pkgs/derivations/contained/${name}" {
            inherit self;
        };
})
