# Xiaomi MiMo Desktop (AI assistant — slides/docs/sheets scheduling, browser
# and computer control) from the official .deb on Xiaomi's CDN.
#
# The desktop page (https://mimo-ai.xiaomimimo.com/desktop/) only advertises
# Windows/macOS; the Linux beta build ships on the same CDN, where both
# `XiaomiMiMo-AI-latest-x64.deb` and the versioned twin below are published.
# Pin the versioned URL — `latest` is a mutable alias that would break the
# hash on every upstream release. Versions are date-based (yymmdd.build),
# so bumping means updating version + hash here.
#
# Electron apps: the tree resolves resources relative to the main binary, so
# the upstream opt/"Xiaomi MiMo AI" layout is installed as-is and only the
# .desktop Exec is rewritten to the wrapper. chrome-sandbox cannot be setuid
# in the store; the sandbox falls back to unprivileged user namespaces, which
# NixOS allows by default (same as the zcode Electron package).
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  bintools,
  # dlopen()ed at runtime (safeStorage keyring, notifications, tray), so not
  # in DT_NEEDED — exposed to the wrapper instead of autoPatchelf.
  libsecret,
  libnotify,
  libayatana-appindicator,
  # The bundled ANGLE libEGL.so dlopens the system GL/Vulkan loaders; without
  # them the GPU process dies at eglInitialize (software-rendered fallback).
  libglvnd,
  vulkan-loader,
  xdg-utils,
  # Electron's system library set (DT_NEEDED of xiaomi-mimo-desktop-ai).
  alsa-lib,
  at-spi2-atk,
  at-spi2-core,
  cairo,
  cups,
  dbus,
  expat,
  glib,
  gtk3,
  libgbm,
  nspr,
  nss,
  pango,
  systemd,
  libX11,
  libxcb,
  libXcomposite,
  libXdamage,
  libXext,
  libXfixes,
  libxkbcommon,
  libXrandr,
  # XDG_DATA_DIRS wants GTK schemas for the file chooser & settings portal.
  gsettings-desktop-schemas,
}:

stdenv.mkDerivation (finalAttrs: {
  pname = "xiaomi-mimo-desktop-ai";
  version = "26.1112.122151";

  src = fetchurl {
    url = "https://mimocode-cdn.xiaomimimo.com/mimocode/mimodesktopai/XiaomiMiMo-AI-${finalAttrs.version}-x64.deb";
    hash = "sha256-jyhGwtRdyZ+hCVVPRD8ebrtdUiJxNsslv7sRUVfyA4E=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    # ar(1) to split the .deb; dpkg is not needed for a plain data payload.
    bintools
  ];

  buildInputs = [
    alsa-lib
    at-spi2-atk
    at-spi2-core
    cairo
    cups
    dbus
    expat
    glib
    gtk3
    libgbm
    nspr
    nss
    pango
    systemd
    libX11
    libxcb
    libXcomposite
    libXdamage
    libXext
    libXfixes
    libxkbcommon
    libXrandr
    # libEGL.so and the main binary link libgcc_s.
    stdenv.cc.cc.lib
  ];

  # Upstream .deb is ar(1) + data.tar.xz; only usr/share and opt/ matter.
  sourceRoot = ".";
  unpackPhase = ''
    runHook preUnpack
    ar x "$src"
    tar -xf data.tar.xz
    runHook postUnpack
  '';

  installPhase = ''
    runHook preInstall

    appDir="$out/share/mimo"
    mkdir -p "$appDir" "$out/bin" "$out/share/applications"
    # Keep the upstream tree intact so bundled libs (libffmpeg.so, ANGLE
    # libEGL.so/libGLESv2.so, vk_swiftshader) resolve next to the binary.
    cp -a "opt/Xiaomi MiMo AI/." "$appDir/"
    chmod -R u+w "$appDir"

    install -Dm644 \
      "usr/share/icons/hicolor/1024x1024/apps/xiaomi-mimo-desktop-ai.png" \
      "$out/share/icons/hicolor/1024x1024/apps/xiaomi-mimo-desktop-ai.png"

    # Rewrite the absolute /opt Exec to the wrapper; keep the upstream
    # StartupWMClass and xiaomi-mimo-ai: scheme handler. The wrapper is named
    # mimo-desktop (not mimo): the app installs its @mimo-ai/cli companion
    # into ~/.bun/bin, which shadows ~/.nix-profile/bin on PATH — a bare
    # `Exec=mimo` would launch the CLI downloader instead of the app.
    substitute "usr/share/applications/xiaomi-mimo-ai.desktop" \
      "$out/share/applications/xiaomi-mimo-ai.desktop" \
      --replace-fail \
        'Exec="/opt/Xiaomi MiMo AI/xiaomi-mimo-desktop-ai" %U' \
        'Exec=mimo-desktop %U'

    # dlopen()ed libs live outside RPATH resolution; xdg-utils backs the
    # in-app "open" actions. Wayland is picked up via the compositor-level
    # ELECTRON_OZONE_PLATFORM_HINT (home/niri), an upstream Electron env var.
    makeWrapper "$appDir/xiaomi-mimo-desktop-ai" "$out/bin/mimo-desktop" \
      --suffix PATH : ${lib.makeBinPath [ xdg-utils ]} \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          libsecret
          libnotify
          libayatana-appindicator
          libglvnd
          vulkan-loader
        ]
      } \
      --prefix XDG_DATA_DIRS : ${
        lib.makeSearchPath "share" [
          gtk3
          gsettings-desktop-schemas
        ]
      }

    runHook postInstall
  '';

  meta = {
    description = "Xiaomi MiMo Desktop — AI assistant with browser and computer control";
    homepage = "https://mimo-ai.xiaomimimo.com/desktop/";
    license = lib.licenses.unfree;
    sourceProvenance = with lib.sourceTypes; [ binaryNativeCode ];
    platforms = [ "x86_64-linux" ];
    mainProgram = "mimo-desktop";
  };
})
