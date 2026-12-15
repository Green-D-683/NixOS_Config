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
            url = "https://lore.kernel.org/intel-gfx/tencent_3496A349FCE9B826471144CFB37798DE7308@qq.com/raw";
            hash = "sha256-vxvGuCD8MHxagyWBmgTxUU+Ddv32hvgLNY2rNVsRJRU=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_E55221A93A9DD8A438C2E1D9E18ECEFBCC05@qq.com/raw";
            hash = "sha256-1C0ZaCln5MZLy+GtKdbTuZzrlXMODXJlrBvUgfvWmDc=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_5DD43C77DFF979575A522595A58F9B40470A@qq.com/raw";
            hash = "sha256-HFWDVwQ5wGdQRHhZPmHtL3j3QyNLjsSLP+CjPvM84pA=";
        })
        (fetchurl {
            url = "https://lore.kernel.org/intel-gfx/tencent_4B4D5022969E4FEF24BDDD2C4993D2D39709@qq.com/raw";
            hash = "sha256-szGwraAOcXHs70Y8OpBy2Fa5iKkb2WjMw+Fv4UJzoqA=";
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
