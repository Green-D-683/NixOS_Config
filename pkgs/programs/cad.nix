{pkgs, ...}: {
    packages = with pkgs; [
        freecad
        # kicad
        cura-appimage
    ];
    programs = [];
}
