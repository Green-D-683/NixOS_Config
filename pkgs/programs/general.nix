{pkgs, ...}: {
    packages = with pkgs;
        [
            widevine-cdm
            spotify
            zed-editor
        ]
        ++ (with pkgs.kdePackages; [
            kio-gdrive
            kaccounts-integration
            kaccounts-providers
            signond

            # kamoso

            kinfocenter

            plasma-browser-integration

            keysmith

            kcharselect

            # Camera
            kamoso
        ]);
    programs = [
        "firefox"
    ];
}
