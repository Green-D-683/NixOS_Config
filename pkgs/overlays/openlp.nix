{inputs, ...}: let
in (self: super: let
    patch = import inputs.nixpkgs-openlp {system = self.stdenv.targetPlatform.system; config.allowBroken = true;};
    lib = inputs.nixpkgs.lib;
in {
    # openlp = ((patch system).openlpFull).overrideAttrs( final: prev:{
    #   LD_LIBRARY_PATH = lib.strings.concatStrings [
    #     prev.LD_LIBRARY_PATH
    #     ":"
    #     (lib.makeLibraryPath (with self; [
    #       util-linux
    #     ]))
    #   ];
    #   propagatedBuildInputs = (with self; [
    #     util-linux
    #   ]) ++ prev.propagatedBuildInputs;
    # });
    openlp =
        ((patch.openlpFull).override {
            python3Packages = self.python3Packages.overrideScope (final: prev: {
                pyqt5 = prev.pyqt5.override {
                    libsForQt5 = self.libsForQt5;
                };
            });
        }).overrideAttrs (final: prev: {
            LD_LIBRARY_PATH =
                prev.LD_LIBRARY_PATH
                + ":"
                + (lib.makeLibraryPath (with self; [
                    curl
                ]));
        });
})
