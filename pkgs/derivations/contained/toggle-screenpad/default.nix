{
    pkgScript,
    kdePackages,
    gnused,
    python3Minimal,
    gnugrep,
    coreutils,
    ...
}:
pkgScript rec {
    name = "toggle-screenpad";
    scriptFile = ./${name}.sh;
    runtimeDeps = [
        kdePackages.libkscreen
        gnused
        python3Minimal
        gnugrep
        coreutils
    ];
}
