{
    self,
    system,
    lib,
    ...
}: final: prev:
lib.genAttrs (self.lib.getSubDirNames "${self.outPath}/pkgs/derivations/contained") (name:
        final.callPackage "${self.outPath}/pkgs/derivations/contained/${name}" {
            inherit self;
        })
