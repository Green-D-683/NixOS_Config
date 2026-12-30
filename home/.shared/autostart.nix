{
    config,
    lib,
    pkgs,
    ...
}: let
    cfg = config.xdg.autostart.applications;

    entry = lib.types.submodule ({name, ...}: {
        options = {
            id = lib.mkOption {
                type = lib.types.str;
                default = name;
                description = "Desktop file name, without the .desktop suffix.";
            };

            package = lib.mkOption {
                type = lib.types.package;
                default = pkgs.${name};
                defaultText = lib.literalExpression "pkgs.<name>";
                description = "Package providing the desktop file.";
            };

            args = lib.mkOption {
                type = lib.types.listOf lib.types.str;
                default = [];
                example = ["--background"];
                description = "Extra arguments for the Exec line.";
            };
        };
    });

    quoteArg = arg: let
        quoted = ''"${lib.escape ["\\" "\"" "`" "$"] arg}"'';
    in
        lib.replaceStrings ["\\" "%"] ["\\\\" "%%"] quoted;

    # Insert before field codes such as %u, only in the main section
    addArgs = pkgs.writeText "add-args.awk" ''
        /^\[/ { main = ($0 == "[Desktop Entry]") }
        main && /^Exec=/ {
          args = ENVIRON["EXTRA_ARGS"]
          if (match($0, /[ \t]+%[fFuUick]/))
            $0 = substr($0, 1, RSTART - 1) " " args substr($0, RSTART)
          else
            $0 = $0 " " args
        }
        { print }
    '';

    desktopFile = app: let
        file = "${app.id}.desktop";
        source = "${app.package}/share/applications/${file}";
        patched =
            pkgs.runCommand "autostart-${app.id}"
            {EXTRA_ARGS = lib.concatMapStringsSep " " quoteArg app.args;}
            ''
                mkdir -p $out
                awk -f ${addArgs} ${lib.escapeShellArg source} > $out/${lib.escapeShellArg file}
            '';
    in
        if app.args == [] then
            source
        else
            "${patched}/${file}";
in {
    options.xdg.autostart.applications = lib.mkOption {
        type = lib.types.attrsOf entry;
        default = {};
        description = "Applications to start on login.";
    };

    config.xdg = {
        autostart.enable = false;
        configFile =
            lib.mapAttrs' (_: cfg: {
                name = "autostart/${cfg.id}.desktop";
                value = {
                    source = desktopFile cfg;
                };
            })
            cfg;
    };
}
