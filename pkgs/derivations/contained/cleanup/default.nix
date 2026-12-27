{
    nix,
    pkgScript,
    ...
}:
pkgScript {
    name = "cleanup";
    scriptFile = ./cleanup.sh;
    runtimeDeps = [
        nix
    ];
}
