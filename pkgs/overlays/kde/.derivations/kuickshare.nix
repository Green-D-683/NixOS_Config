# KuickShare 2.1.0
# Build:  nix-build -E 'with import <nixpkgs> {}; kdePackages.callPackage ./package.nix {}'
# Needs Qt >= 6.11 (use nixos-unstable if your channel is older).
{
    lib,
    stdenv,
    fetchFromGitHub,
    rustPlatform,
    cargo,
    rustc,
    cmake,
    ninja,
    pkg-config,
    protobuf,
    gettext,
    dbus,
    xdg-utils,
    wl-clipboard,
    extra-cmake-modules,
    wrapQtAppsHook,
    qtbase,
    qtdeclarative,
    qtsvg,
    qtwayland,
    kirigami,
    kirigami-addons,
    ki18n,
    kcoreaddons,
    kcrash,
    kdbusaddons,
    qqc2-desktop-style,
}:
stdenv.mkDerivation (finalAttrs: {
    pname = "kuickshare";
    version = "2.1.0";

    src = fetchFromGitHub {
        owner = "the-beper";
        repo = "KuickShare";
        tag = "v${finalAttrs.version}";
        hash = "sha256-V4FwbVuFMg2EmE7+a5NxHv7rIsKjmtZeZPswC4GakAw=";
    };

    # Reads Cargo.lock from the fetched source (import-from-derivation).
    # For nixpkgs submission, switch to rustPlatform.fetchCargoVendor.
    cargoDeps = rustPlatform.importCargoLock {
        lockFile = "${finalAttrs.src}/Cargo.lock";
    };

    # Keep store paths out of the autostart and Dolphin entries written to $HOME,
    # so they survive upgrades and garbage collection.
    postPatch = ''
        substituteInPlace src/shell/autostart.cpp src/shell/dolphinmenu.cpp \
          --replace-fail 'quoteForExec(QCoreApplication::applicationFilePath())' \
                         'quoteForExec(QStringLiteral("kuickshare"))'
    '';

    nativeBuildInputs = [
        cargo
        rustc
        rustPlatform.cargoSetupHook
        cmake
        ninja
        pkg-config
        protobuf
        gettext
        extra-cmake-modules
        wrapQtAppsHook
    ];

    buildInputs = [
        dbus
        qtbase
        qtdeclarative
        qtsvg
        qtwayland
        kirigami
        kirigami-addons
        ki18n
        kcoreaddons
        kcrash
        kdbusaddons
        qqc2-desktop-style
    ];

    env.PROTOC = lib.getExe' protobuf "protoc";

    # The repo already has a build/ directory, so use another name.
    cmakeDir = "../src/shell";
    cmakeBuildDir = "nix-build";
    cmakeFlags = [(lib.cmakeBool "BUILD_TESTING" false)];

    preConfigure = ''
        cmakeFlagsArray+=("-DKUICKSHARED_PATH=$PWD/target/release/kuickshared")
    '';

    # Build the Rust daemon first; CMake installs it next to the GUI.
    preBuild = ''
        (cd .. && cargo build --release --locked --offline -j "$NIX_BUILD_CORES")
    '';

    # Wrap only the GUI. The GUI identifies a running daemon by its process name,
    # which a wrapper would change.
    dontWrapQtApps = true;
    postFixup = ''
        wrapQtApp $out/bin/kuickshare \
          --suffix PATH : ${lib.makeBinPath [xdg-utils wl-clipboard]}
    '';

    meta = {
        description = "Quick Share client for KDE Plasma";
        homepage = "https://github.com/the-beper/KuickShare";
        changelog = "https://github.com/the-beper/KuickShare/releases/tag/v${finalAttrs.version}";
        # The app is GPL-3.0-or-later; the bundled rqs_lib is GPL-3.0-only.
        license = lib.licenses.gpl3Only;
        mainProgram = "kuickshare";
        platforms = lib.platforms.linux;
    };
})
