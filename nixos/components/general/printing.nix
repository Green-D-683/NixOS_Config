{
    config,
    pkgs,
    lib,
    ...
}: {
    config = {
        # Enable CUPS to print documents.
        services = {
            printing = {
                enable = true;
                drivers = lib.optionals (pkgs.stdenv.targetPlatform.system == "x86_64-linux") [
                    pkgs.cups-brother-hll3230cdw
                ];
            };
        };
    };
}
