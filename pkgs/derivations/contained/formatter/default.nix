{
    treefmt,
    alejandra,
    shfmt,
    fetchFromGitHub,
    formats,
    writeShellApplication,
    coreutils,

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
        settings.formatter = {
            nix = {
                command = "${alejandra_pkg}/bin/alejandra";
                options = [
                    "--experimental-config"
                    ((formats.toml {}).generate "alejandra.toml" configFinal)
                ];
                includes = ["*.nix"];
            };
            shell = {
                command = lib.getExe (writeShellApplication {
                    name = "shfmt-treefmt";
                    runtimeInputs = [coreutils shfmt];
                    text = ''
                        for f in "$@"; do
                          if [[ "$(realpath "$f")" == "$PWD"/* ]]; then
                            # nix fmt: a real file in the repo
                            shfmt -w --apply-ignore "$f"
                          else
                            # --stdin: a temp file outside the repo
                            out="$(mktemp)"
                            shfmt --filename "$PWD/stdin.sh" < "$f" > "$out"
                            cat "$out" > "$f"
                            rm "$out"
                          fi
                        done
                    '';
                });
                includes = ["*.sh"];
            };
        };
    }
