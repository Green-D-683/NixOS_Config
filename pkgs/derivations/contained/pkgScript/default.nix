{
    writeScriptBin,
    symlinkJoin,
    makeWrapper,
    ...
}: {
    name,
    scriptFile,
    runtimeDeps ? [],
}: let
    script = (writeScriptBin "${name}" (builtins.readFile scriptFile)).overrideAttrs (old: {
        buildCommand = "${old.buildCommand}\n patchShebangs $out";
    });
in
    symlinkJoin {
        inherit name;
        paths = [script] ++ runtimeDeps;
        buildInputs = [makeWrapper];
        postBuild = "wrapProgram $out/bin/${name} --prefix PATH : $out/bin";
    }
