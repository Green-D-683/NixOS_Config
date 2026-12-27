{
    pkgScript,
    kdePackages,
    gnused,
    gnugrep,
    coreutils,
    python3Minimal,
    ...
}:
pkgScript rec {
    name = "screenPadOff";
    scriptFile = ./${name}.sh;
    runtimeDeps = [
        kdePackages.libkscreen
        gnused
        gnugrep
        coreutils
        python3Minimal
    ];
}
