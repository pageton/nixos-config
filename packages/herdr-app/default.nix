# Package the Herdr desktop app (GPUI-based terminal/agent manager, Rust+Zig)
# and its herdr-core (hc) backend from upstream's release server.
#
# herdr-app publishes no GitHub releases: the versioned artifacts live on
# https://releases.herdr.dev with per-target manifests (app/latest.json,
# core/<version>/manifest.json) whose sha256 entries are pinned below. The
# app needs herdr-core, which upstream ships as a separate static binary;
# it is discovered at runtime through PATH (core_bin.rs find()), so both go
# into one bin/ and are always found together.
#
# Two upstream behaviors are deliberately neutralized for Nix:
# - Self-update: update.rs only treats the install as updatable when
#   herdr-app.svg sits beside the binary (find_root()'s release-layout
#   marker). The icon is installed into share/icons instead of bin/, so the
#   updater never engages against a read-only store path. [update]
#   version_check-style settings are not consulted for this path.
# - Core drift: HERDR_CORE_DIRS replaces every place Herdr would look for
#   hc (PATH, ~/.local/bin, ~/.nix-profile/bin, login-shell PATH). Pinning
#   it to the package keeps the app from adopting a stray core that its
#   own `hc update` flow may drop into ~/.local/bin.
{
  lib,
  stdenv,
  fetchurl,
  autoPatchelfHook,
  makeWrapper,
  libxcb,
  libxkbcommon,
  wayland,
  libGL,
  vulkan-loader,
}:

let
  version = "0.1.18";
  # core_min in app/latest.json is 0.1.11; pin the current core release.
  coreVersion = "0.1.23";

  appSrc = fetchurl {
    url = "https://releases.herdr.dev/app/${version}/herdr-app-linux-x86_64.tar.gz";
    hash = "sha256-ihHt153UCzSfcobPUZELYuIRNtr48DAFqf0sTcWDD4M=";
  };

  coreSrc = fetchurl {
    url = "https://releases.herdr.dev/core/${coreVersion}/herdr-core-linux-x86_64.tar.gz";
    hash = "sha256-wneaGD2NrlGD4Io0krf8sk6V1domOGQoNlqISpwCBm0=";
  };
in
stdenv.mkDerivation {
  pname = "herdr-app";
  inherit version;

  src = appSrc;
  sourceRoot = "herdr-app";

  nativeBuildInputs = [
    autoPatchelfHook
    makeWrapper
  ];

  # DT_NEEDED: libxcb.so.1, libxkbcommon.so.0, libgcc_s.so.1 — everything
  # else (ghostty renderer, fontconfig/harfbuzz, freetype) is statically
  # linked in.
  buildInputs = [
    libxcb
    libxkbcommon
    stdenv.cc.cc.lib
  ];

  installPhase = ''
    runHook preInstall

    mkdir -p "$out/bin" "$out/share/applications" "$out/share/icons/hicolor/scalable/apps"

    install -m755 herdr-app "$out/bin/herdr-app"
    install -m644 herdr-app.svg "$out/share/icons/hicolor/scalable/apps/herdr-app.svg"

    # herdr-core is a static-pie binary; unpack it from its own release
    # artifact. `hc` beside it mirrors upstream's installer (the app also
    # accepts a plain `herdr-core` name; mods call `hc`).
    coreTmp=$(mktemp -d)
    tar -xzf ${coreSrc} -C "$coreTmp"
    install -m755 "$coreTmp/herdr-core" "$out/bin/herdr-core"
    ln -s herdr-core "$out/bin/hc"

    # Upstream desktop entry (distribution/install.sh), pointed at the
    # profile-resolvable binary name.
    cat > "$out/share/applications/herdr-app.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Herdr
Comment=Terminals and coding agents that keep running
Exec=herdr-app
Icon=herdr-app
Terminal=false
Categories=Development;
StartupWMClass=herdr-app
EOF

    # GPUI dlopens these at runtime (not in DT_NEEDED, so autoPatchelf
    # cannot see them): Wayland client/egl, xkbcommon-x11, EGL and the
    # Vulkan loader (whose nixpkgs build resolves ICDs from
    # /run/opengl-driver). Keep the update-neutralizing vars documented
    # above with the wrapper.
    wrapProgram "$out/bin/herdr-app" \
      --prefix LD_LIBRARY_PATH : ${
        lib.makeLibraryPath [
          libxcb
          libxkbcommon
          wayland
          libGL
          vulkan-loader
        ]
      } \
      --set-default HERDR_CORE_DIRS "$out/bin"

    runHook postInstall
  '';

  meta = {
    description = "Desktop terminal for managing terminals and coding agents, with a persistent herdr-core backend";
    homepage = "https://github.com/herdrdev/herdr-app";
    license = lib.licenses.asl20;
    platforms = [ "x86_64-linux" ];
    mainProgram = "herdr-app";
  };
}
