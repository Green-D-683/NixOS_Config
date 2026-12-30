{
    config,
    lib,
    ...
}: {
    programs.plasma = {
        desktop = {
            mouseActions = {
                leftClick = "applicationLauncher";
                middleClick = "contextMenu";
                rightClick = "contextMenu";
                verticalScroll = "switchWindow";
            };
        };
    };
}
