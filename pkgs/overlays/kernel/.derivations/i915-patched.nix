{
    stdenv,
    fetchurl,
    kernel,
    kernelModuleMakeFlags,
    lib,
}:
stdenv.mkDerivation {
    pname = "i915-patched";
    inherit (kernel) version src;

    patches = [
        # V2
        # (fetchurl {
        #     url = "https://lore.kernel.org/intel-gfx/tencent_29E977263911A2CF7F7754DEC2963C49D808@qq.com/raw";
        #     hash = "sha256-AOZaxitsDACu7Yt1PM41a8xycWkLBt9kkZjHdiykJZY=";
        # })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_93272D0F936CD26D4C32227E9EDDEF06BC09@qq.com/raw";
            hash = "sha256-BgrRAQd4k0y/F5Jtrj2wnjdbA3igN4EkwH6Gdo0TsY4=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_C9FAB9C95E04FFF3D39D98F79C6546924706@qq.com/raw";
            hash = "sha256-4krPxI5IQaIq9hSqFekVJKSVzb98ZOPM71vA/evDUvI=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_EFD9E5AED07BD3522CE9357DC5442EA2EA05@qq.com/raw";
            hash = "sha256-Uilyp6P2VGel5kmkWzZKyrmnUjaFXkm5dajdEa+1sgE=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_79072628117CCF277729DE5D96464945E908@qq.com/raw";
            hash = "sha256-kI497/HA9IvPeAfrROxjhhFPsioAqfVppKF8TNPAZXw=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_E7D25D7A81497E84C9B3FBDD88F7A8255506@qq.com/raw";
            hash = "sha256-2taXEI0cZljZ7Yn4MJKtULnHCVF9dC4nRR2B/gZsJcs=";
        })
    ];

    enableParallelBuilding = true;

    nativeBuildInputs = kernel.moduleBuildDependencies;
    makeFlags =
        kernelModuleMakeFlags
        ++ [
            "-C"
            "${kernel.dev}/lib/modules/${kernel.modDirVersion}/build"
        ];

    preBuild = ''
        makeFlagsArray+=("M=$PWD/drivers/gpu/drm/i915")
        buildFlagsArray+=("KCFLAGS=-I$PWD/include/trace")
    '';

    buildFlags = ["modules"];

    installFlags = [
        "INSTALL_MOD_PATH=${placeholder "out"}"
        "INSTALL_MOD_DIR=extra"
        "DEPMOD=true"
    ];
    installTargets = ["modules_install"];
}
