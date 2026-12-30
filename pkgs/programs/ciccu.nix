{pkgs, ...}: {
    packages = with pkgs; [
        #openlp
    ];
    programs = [
        "firefox"
    ];
}
