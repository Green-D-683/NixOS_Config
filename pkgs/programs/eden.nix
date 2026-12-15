{pkgs, ...}: {
    packages = with pkgs; [
        kdePackages.kdenlive
        audacity
    ];
    programs = [
        "firefox"
    ];
}
