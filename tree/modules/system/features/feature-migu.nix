{inputs, ...}: {
  flake.modules.nixos.feature-migu = {pkgs, ...}: let
    runtimeLibs = with pkgs; [
      alsa-lib
      libX11
      libxkbcommon
      wayland
      vulkan-loader
      libGL
    ];

    migu = pkgs.rustPlatform.buildRustPackage {
      pname = "desktop-migu";
      version = "0.2.2";

      src = inputs.desktop-migu;

      cargoLock.lockFile = "${inputs.desktop-migu}/Cargo.lock";

      MIGU_VERSION = "0.2.2";

      doCheck = false;

      nativeBuildInputs = with pkgs; [
        pkg-config
        makeWrapper
        addDriverRunpath
      ];

      buildInputs = runtimeLibs;

      postInstall = ''
        install -Dm644 packaging/linux/net.mercen.migu.desktop \
          $out/share/applications/net.mercen.migu.desktop

        substituteInPlace $out/share/applications/net.mercen.migu.desktop \
          --replace-fail 'Exec=migu' "Exec=$out/bin/migu"

        if [ -f assets/icons/icon-256.png ]; then
          install -Dm644 assets/icons/icon-256.png \
            $out/share/icons/hicolor/256x256/apps/net.mercen.migu.png
        fi

        if [ -f assets/icons/icon-512.png ]; then
          install -Dm644 assets/icons/icon-512.png \
            $out/share/icons/hicolor/512x512/apps/net.mercen.migu.png
        fi

        install -Dm644 LICENSE \
          $out/share/licenses/desktop-migu/LICENSE

        install -Dm644 CREDITS.md \
          $out/share/doc/desktop-migu/CREDITS.md

        if [ -f assets/fonts/MiguRound-LICENSE.txt ]; then
          install -Dm644 assets/fonts/MiguRound-LICENSE.txt \
            $out/share/licenses/desktop-migu/MiguRound-LICENSE.txt
        fi
      '';

      postFixup = ''
        addDriverRunpath "$out/bin/migu"

        wrapProgram "$out/bin/migu" \
          --prefix LD_LIBRARY_PATH : "${pkgs.lib.makeLibraryPath runtimeLibs}"
      '';

      meta = {
        description = "Hatsune Miku 3D desktop pet";
        homepage = "https://migu.mercen.net/";
        mainProgram = "migu";
        platforms = ["x86_64-linux"];
      };
    };
  in {
    environment.systemPackages = [migu];
  };
}
