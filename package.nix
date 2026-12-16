{
  pkgs ? import <nixpkgs> { },
  lib,
  fetchurl,
}:

let
  pname = "fightcade";
  version = "2.1.45";

  app = pkgs.stdenvNoCC.mkDerivation {
    inherit pname version;

    srcs = [
      (fetchurl {
        url = "https://web.fightcade.com/download/Fightcade-linux-latest.tar.gz";
        hash = "sha256-mIDL+ptuSk7Oq3UMHYJdPHU65LH4S1PfQhgp4UI8UL4=";
      })

      (pkgs.fetchFromGitHub {
        owner = "fabricioanciaes";
        repo = "fc2json";
        rev = "v11";
        hash = "sha256-zPPdgzvWVHo6/PDXVjhaF824LSr+z4V9vBDLBxuro68=";
        name = "fc2json";
      })
    ];

    sourceRoot = ".";

    installPhase = ''
            runHook preInstall

            mkdir -p "$out/bin"
            cp -ra Fightcade/*.sh "$out/bin"
            cp -ra Fightcade/*.desktop "$out/bin"
            cp -ra Fightcade/emulator/ "$out/bin"
            cp -ra Fightcade/fc2-electron/ "$out/bin"
            cp -ra Fightcade/ROMs/ "$out/bin"
            cp -ra Fightcade/fcade-upd "$out/bin"
            cp -ra fc2json/*.json "$out/bin/emulator"
      			cp "$out/bin/emulator/fbneo/config/fcadefbneo.default.ini" "$out/bin/emulator/fbneo/config/fcadefbneo.ini"
      			sed -i "s/bModelessMenu 0/bModelessMenu 1/g" "$out/bin/emulator/fbneo/config/fcadefbneo.ini"
            runHook postInstall
    '';
  };
  dataDir = "$HOME/.local/share/fightcade";

  fightcadeQuarkDesktop = pkgs.makeDesktopItem {
    name = "fcade-quark";
    desktopName = "Fightcade Replay";
    exec = "fightcade-fcade %U";
    terminal = false;
    mimeTypes = [ "x-scheme-handler/fcade" ];
    categories = [ "Game" ];
  };
  fightcadeDesktop = pkgs.makeDesktopItem {
    name = "Fightcade";
    desktopName = "Fightcade";
    comment = "Fightcade";
    exec = "fightcade %U";
    terminal = false;
    mimeTypes = [ "x-scheme-handler/fcade" ];
    categories = [
      "Game"
      "Emulator"
      "ArcadeGame"
    ];
    icon = "${app}/bin/fc2-electron/resources/app/icon.png";
  };
in
pkgs.buildFHSEnv {
  inherit pname version;

  targetPkgs =
    ps: with ps; [
      app
      alsa-lib
      at-spi2-core
      atk
      cairo
      cups
      dbus
      expat
      fontconfig
      freetype
      gdk-pixbuf
      glib
      glibc
      gtk3
      libdrm
      libgbm
      libGL
      libxkbcommon
      libxshmfence
      libX11
      libxcb
      libXcomposite
      libXcursor
      libXdamage
      libXext
      libXfixes
      libXi
      libXrandr
      libXrender
      libXScrnSaver
      libXtst
      mesa
      nss
      nspr
      pango
      udev
      vulkan-loader
      zlib
    ];

  extraInstallCommands = ''
		mkdir -p "$out/share/applications" "$out/bin"
		cp "${fightcadeDesktop}/share/applications/"*.desktop "$out/share/applications/"
		cp "${fightcadeQuarkDesktop}/share/applications/"*.desktop "$out/share/applications/"
		cat > "$out/bin/fightcade-fcade" <<'EOF'
		#!/usr/bin/env bash
		set -euo pipefail
		exec fightcade --fcade "$1"
		EOF
		chmod +x "$out/bin/fightcade-fcade"
  '';

  runScript = pkgs.writeShellScript "fightcade-launch" ''
    set -euo pipefail

    TARGET_DIR="${dataDir}"

    if [ ! -e "$TARGET_DIR" ]; then
      mkdir -p "$TARGET_DIR"
      cp -r --no-preserve=mode,ownership "${app}/bin/emulator" "$TARGET_DIR/"
      cp -r --no-preserve=mode,ownership "${app}/bin/ROMs" "$TARGET_DIR/"
      chmod -R u+rwX "$TARGET_DIR"
    fi

    if [ "''${1:-}" = "--fcade" ]; then
      shift
      cd "$TARGET_DIR/emulator"
      exec ./fcade "$@"
    fi

    cd "$TARGET_DIR"
    exec "${app}/bin/fc2-electron/fc2-electron" --no-sandbox "$@"
  '';

  meta = {
    description = "Example program running inside an FHS environment";
    platforms = lib.platforms.linux;
    mainProgram = pname;
  };
}
