# Package the JetBrains ThinkRail desktop app (Electrobun/Bun + WebKitGTK)
# from a GitHub release.
#
# The `thinkrail-desktop-linux-x64.tar.gz` asset is only a wrapper: it ships a
# Zig installer that embeds the app payload. Upstream publishes the very same
# payload as a standalone archive whose hash is pinned in the release
# SHA256SUMS manifest — this is what the installer unpacks into ~/.local/share,
# so fetch it directly and install the tree declaratively instead of running
# the installer at build time.
#
# channel "stable" ships `stable-linux-x64-ThinkRail-<version>.tar.zst` with a
# `ThinkRail/` archive root and `ThinkRail.desktop` entry. "canary" (nightlies)
# differs in three ways: the asset name doubles the channel
# (`canary-linux-x64-ThinkRail-canary-<version>.tar.zst`), the archive root is
# `ThinkRail-canary/`, and the desktop entry is `ThinkRail-canary.desktop`.
{
  channel ? "stable",

  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  zstd,
  git,
  # Native folder/file picker host command (ThinkRail shells out to zenity or
  # kdialog when the webview needs a system dialog).
  zenity,
  # Linux desktop runtime required by the bundled native wrapper
  # (WebKitGTK renderer, GTK3 UI, tray icon, SVG assets).
  gtk3,
  webkitgtk_4_1,
  libayatana-appindicator,
  librsvg,
  gsettings-desktop-schemas,
  glib-networking,
  dconf,
}:
let
  version = "0.5.0";
  # Channel-specific asset and desktop-entry names (see header).
  assetName =
    if channel == "canary"
    then "canary-linux-x64-ThinkRail-canary-${version}"
    else "stable-linux-x64-ThinkRail-${version}";
  desktopEntry =
    if channel == "canary" then "ThinkRail-canary.desktop" else "ThinkRail.desktop";
in
stdenv.mkDerivation (finalAttrs: {
  pname = "thinkrail";
  inherit version;

  src = fetchurl {
    url = "https://github.com/JetBrains/thinkrail/releases/download/v${finalAttrs.version}/${assetName}.tar.zst";
    hash = "sha256-SSiSNcPgLViaz3L/BMyK45JeqPD4YWVVSWuVxJCI/Js=";
  };

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
    zstd
  ];

  buildInputs = [
    gtk3
    webkitgtk_4_1
    libayatana-appindicator
    librsvg
    # libNativeWrapper.so links against libstdc++/libgcc_s.
    stdenv.cc.cc.lib
  ];

  # No build: install the upstream tree as-is. The main process resolves its
  # resources (Resources/, version.json, libElectrobunCore.so) relative to the
  # bun executable path, so the bin/ + Resources/ layout must stay intact.
  installPhase = ''
    runHook preInstall

    appDir="$out/share/thinkrail"
    mkdir -p "$appDir" "$out/bin" "$out/share/applications"
    # The unpacked tree is the archive's single top-level directory
    # (ThinkRail/ for stable, ThinkRail-canary/ for canary).
    cp -a . "$appDir/"
    chmod -R u+w "$appDir"

    # Upstream desktop entry; point it at the wrapped launcher and a themed
    # icon instead of the adjacent-file Exec=launcher/Icon=appIcon.
    install -Dm644 \
      "$appDir/Resources/appIcon.png" \
      "$out/share/icons/hicolor/512x512/apps/thinkrail.png"
    substitute ${desktopEntry} "$out/share/applications/thinkrail.desktop" \
      --replace-fail "Exec=launcher" "Exec=thinkrail" \
      --replace-fail "Icon=appIcon" "Icon=thinkrail"

    # The launcher preflight-dlopens the desktop stack by soname and then
    # spawns bun with Resources/main.js, so keep the libraries visible even
    # where RPATHs do not apply (bare dlopen lookups).
    #
    # No WEBKIT_DISABLE_DMABUF_RENDERER default here: since 0.5.0 the app's
    # own entry sets it to 1 on Linux unless already defined, working around
    # WebKitGTK's DMABUF renderer failing to allocate GBM buffers on NVIDIA
    # (GLXBadWindow + "Failed to create GBM buffer", blank webview).
    makeWrapper "$appDir/bin/launcher" "$out/bin/thinkrail" \
      --prefix PATH : ${
        lib.makeBinPath [
          git
          zenity
        ]
      } \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          gtk3
          webkitgtk_4_1
          libayatana-appindicator
          librsvg
        ]
      } \
      --prefix XDG_DATA_DIRS : ${
        lib.makeSearchPath "share" [
          gtk3
          gsettings-desktop-schemas
        ]
      } \
      --prefix GIO_EXTRA_MODULES : ${
        lib.makeSearchPath "lib/gio/modules" [
          glib-networking
          dconf.lib
        ]
      } \
      --set GDK_PIXBUF_MODULE_FILE ${librsvg}/lib/gdk-pixbuf-2.0/2.10.0/loaders.cache \
      --set-default THINKRAIL_NO_ANALYTICS 1

    runHook postInstall
  '';

  meta = {
    description = "JetBrains incubator desktop IDE built around the pi coding agent";
    homepage = "https://github.com/JetBrains/thinkrail";
    license = lib.licenses.asl20;
    platforms = lib.platforms.linux;
    mainProgram = "thinkrail";
  };
})
