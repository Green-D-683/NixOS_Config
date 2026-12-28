{lib, ...}: final: prev: {
    kdePackages = prev.kdePackages.overrideScope (
        kfinal: kprev:
            lib.genAttrs
            (lib.dirOps.getDirNamesOnly ./.derivations)
            (f: kfinal.callPackage ./.derivations/${f}.nix {})
    );
}
