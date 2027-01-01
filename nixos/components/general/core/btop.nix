# There isn't actually any secrets here, don't bother looking...
{pkgs, ...}: {
    config = {
        security = {
            wrappers.btop = {
                source = "${pkgs.btop}/bin/btop";
                capabilities = "cap_perfmon+ep";
                owner = "root";
                group = "root";
            };
        };
        environment.systemPackages = with pkgs; [
            # Keep Btop Desktop File
            (runCommandLocal "btop.desktop" {} ''
                mkdir -p $out
                cp -R ${pkgs.btop}/share $out
            '')
        ];
    };
}
