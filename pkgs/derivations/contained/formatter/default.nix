{
    treefmt,
    alejandra,
    fetchFromGitHub,
    formats,

    self,
    lib,
    configOverrides ? {},
    ...
}: let
    configBase = {
        indentation = "FourSpaces";
        preserve_one_line_attr_sets = true;
        if_then_on_one_line = true;
    };
    configFinal = self.lib.mergeAttrsRecComb configBase configOverrides;
    alejandra_pkg =
        if lib.versionAtLeast alejandra.version "4.2" then
            alejandra
        else
            alejandra.overrideAttrs (old: {
                version = "4.2-pre";
                src = fetchFromGitHub {
                    owner = "kamadorueda";
                    repo = "alejandra";
                    rev = "e03126cf2cb58a2c07a138277e75acfd82ba1023";
                    hash = "sha256-wyYMQ8Z/YeAdQ69DtFO/cixMnvazwuonLi2K7y00+vM=";
                };
                cargoHash = "sha256-GGEWU5G+mfaX0stusxQv5559sbD5++UT2FGDPiNc/Dw=";
            });
in
    treefmt.withConfig {
        settings.formatter.default = {
            command = "${alejandra_pkg}/bin/alejandra";
            options = [
                "--experimental-config"
                ((formats.toml {}).generate "alejandra.toml" configFinal)
            ];
            includes = ["*.nix"];
        };
    }
