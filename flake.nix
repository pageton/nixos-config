{
  description = "NixOS + Home-Manager flake";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-stable.url = "github:nixos/nixpkgs/nixos-26.05";
    # TEMPORARY: brave was dropped from nixos-unstable 2026-11-03 (no
    # committer among its maintainers to unblock security updates) and
    # re-added 2026-11-07 (nixpkgs PR #584534, backported to 26.05 as
    # #584546). The re-add has not reached the nixos-unstable channel
    # branch yet, so bridge the re-added package from nixos-26.05.
    # Remove this input and the brave overlay below once nixpkgs.brave
    # evaluates again on unstable.
    nixpkgs-brave.url = "github:NixOS/nixpkgs/nixos-26.05";
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    spicetify-nix = {
      url = "github:Gerg-L/spicetify-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixcord = {
      url = "github:FlameFlag/nixcord";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri.url = "github:sodiboo/niri-flake"; # Do NOT follow nixpkgs — mesa compatibility

    # Noctalia v5: native C++ desktop shell (bar/launcher/control-center/
    # notifications/lock/power-menu). The ACTIVE shell — see home/noctalia/.
    # v5 is a fresh architecture (TOML config, Luau plugins) — does not conflict
    # with any v4 install. Binary: `noctalia`; IPC: `noctalia msg <command>`.
    # NOTE: v5 has NO Stylix target (unlike v4's noctalia-shell.enable); theme is
    # hand-mirrored via programs.noctalia.settings in home/noctalia/.
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Noctalia Greeter: greetd-based display manager matching the Noctalia shell
    # aesthetic. Replaces DankGreeter. Syncs palette/wallpaper/font from the
    # running shell via sync.toml. See nixos/modules/greetd.nix.
    noctalia-greeter = {
      url = "github:noctalia-dev/noctalia-greeter";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nvf = {
      url = "github:notashelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-wallpaper = {
      url = "github:lunik1/nix-wallpaper";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Zellij session-manager TUI (list/create/attach/kill). Installed by
    # home/programs/terminal/zellij/tui.nix and bound to Mod+Return in
    # home/niri/bindings.nix.
    zellij-tui.url = "github:pageton/zellij-tui";
    # Agent CLIs and desktop apps update faster than the pinned nixpkgs.
    # Keep this input's own tested Nixpkgs pin instead of using `follows`.
    llm-agents.url = "github:numtide/llm-agents.nix";
    # Skill content only; pin it separately from the agent executables.
    mattPocockSkills = {
      url = "github:mattpocock/skills";
      flake = false;
    };
    # Chrome DevTools skill content. The repo ships several skill bundles;
    # home/ai/skills.nix links only chrome-devtools-cli, which drives the
    # chrome-devtools binary built by home/ai/chrome-devtools.
    chromeDevToolsMcp = {
      url = "github:ChromeDevTools/chrome-devtools-mcp/ae0aaef884c41445d83f86f099ef211f4584b791";
      flake = false;
    };
    # UI/UX design skill bundles (banner, brand, design-system, ui-ux-pro-max…).
    # home/ai/skills.nix links every bundle and patches ui-ux-pro-max's
    # SKILL.md, whose commands only resolve inside a Claude plugin install.
    uiUxProMaxSkills = {
      url = "github:nextlevelbuilder/ui-ux-pro-max-skill/477bcb28c9812b385cb51a4605ddf30d7b2266e2";
      flake = false;
    };
    # Full upstream Karpathy coding guidelines for all discovered agents.
    # Pi's global instructions carry a concise adaptation (pi-base/AGENTS.md);
    # this pinned skill provides the complete reference on demand.
    karpathySkills = {
      url = "github:multica-ai/andrej-karpathy-skills/2c606141936f1eeef17fa3043a72095b4765b9c2";
      flake = false;
    };
    # Uncle Bob's disciplined engineering skill (make it work, make it right).
    # The repo root IS the skill (SKILL.md at top level).
    ubModeSkills = {
      url = "github:unclebob/ub-mode/57a8bdd28e45ed41900ace0bafa2ff76dd9ed70f";
      flake = false;
    };
  };

  outputs =
    {
      # self omitted — not currently needed. Add back as a parameter to access:
      #   self.lastModifiedDate — for version strings
      #   self.outPath          — for embedding repo path
      #   self.rev              — for git revision in prompts
      # Pattern: add `self` to the destructured inputs, then pass
      # `inherit (self) outPath lastModifiedDate;` via specialArgs.
      nixpkgs,
      nixpkgs-stable,
      home-manager,
      ...
    }@inputs:
    let
      system = "x86_64-linux";
      homeStateVersion = "26.05";
      user = "sadiq";
      constants = import ./shared/constants.nix;
      nixpkgsConfig = {
        allowUnfree = true; # Allow proprietary packages
        # The Android SDK components used by the pi-re lab (packages/
        # android-re-toolchain) require explicit license acceptance.
        android_sdk.accept_license = true;
        allowBroken = false; # Don't allow broken packages
        allowInsecure = false; # Don't allow insecure packages
        allowUnsupportedSystem = false; # Don't allow unsupported systems
      };
      pkgs = import nixpkgs {
        inherit system;
        config = nixpkgsConfig;
        overlays = [
          # libdisplay-info_0_2 was removed from nixpkgs-unstable but niri's
          # overlay still requires exactly 0.2.0. Bridge it from niri's own
          # pinned nixpkgs (see niri input note: mesa compatibility).
          (_final: prev: {
            libdisplay-info_0_2 =
              inputs.niri.inputs.nixpkgs.legacyPackages.${_final.stdenv.hostPlatform.system}.libdisplay-info_0_2;
          })
          inputs.niri.overlays.niri
          # TEMPORARY brave bridge — see the nixpkgs-brave input note.
          (_final: prev: {
            brave = inputs.nixpkgs-brave.legacyPackages.${_final.stdenv.hostPlatform.system}.brave;
          })
          # TEMPORARY mitmproxy test fix — unstable's mitmproxy 12.3.0 fails its
          # pytest check on python 3.14: CPython's ssl module rejects chains
          # signed by the compromised eMudhra intermediates (CVE-2026-115557,
          # python/cpython#160040), so test_emudhra cannot pass. nixpkgs master
          # fixed this via mitmproxy 12.3.1 + an upstream test patch
          # (nixpkgs commit bumping to 12.3.1); once nixos-unstable ships
          # >= 12.3.1, remove this overlay.
          (_final: prev: {
            mitmproxy = prev.mitmproxy.overridePythonAttrs (old: {
              disabledTests = (old.disabledTests or [ ]) ++ [ "test_emudhra" ];
            });
          })
          (
            final: prev:
            let
              # Shared package overrides applied to every python interpreter so that
              # ALL package set references (python3Packages, python3.pkgs,
              # python313Packages, python313.pkgs) inherit them.
              # overrideScope on python3Packages alone only affects that one alias;
              # jetbrains-mono builds via python313, bypassing a python3-only override.
              pythonPackageOverrides = _: pyPrev: {
                picosvg = pyPrev.picosvg.overridePythonAttrs (_: {
                  doCheck = false;
                });
                # googlefonts moved the v0.16.0 tag upstream; nixpkgs' pinned
                # src hash is stale and fails on fresh builds (hash mismatch).
                # Pin the commit the tag currently points at. Remove once
                # nixpkgs updates the hash.
                nanoemoji = pyPrev.nanoemoji.overridePythonAttrs (_: {
                  src = prev.fetchFromGitHub {
                    owner = "googlefonts";
                    repo = "nanoemoji";
                    rev = "4e2ade0ab833eab1cfb6006edbfc96af5aa1d61e";
                    hash = "sha256-FysyKC01XBnRiur5RR9fcsTxQqE8x0JJHSoe3q6JtKc=";
                  };
                  doCheck = false;
                });
                gftools = pyPrev.gftools.overridePythonAttrs (_: {
                  doCheck = false;
                });
              };
            in
            {
              # OpenLDAP: test017-syncreplication-refresh is a known flaky test that
              # fails intermittently due to timing in sync replication checks.
              # Pulled in by lutris as a transitive dependency.
              openldap = prev.openldap.overrideAttrs (_: {
                doCheck = false;
              });
              # udiskie: test_keyutils uses kernel keyring syscalls (add_key,
              # keyctl_read) that fail in the Nix sandbox. Package itself works.
              udiskie = prev.udiskie.overridePythonAttrs (_: {
                doCheck = false;
              });
              # cloudflared 2026.8.x: TestReadClientEvent_InvalidWebSocketMessageType
              # panics with "Fail in goroutine after test has completed" — upstream
              # test race (a goroutine asserts via require.NoError after the test
              # returned). Deterministic under go 1.26.7. Remove once
              # upstream/nixpkgs ships the test fix.
              cloudflared = prev.cloudflared.overrideAttrs (_: {
                doCheck = false;
              });
              python3 = prev.python3.override { packageOverrides = pythonPackageOverrides; };
              python3Packages = final.python3.pkgs;
              python313 = prev.python313.override { packageOverrides = pythonPackageOverrides; };
              python313Packages = final.python313.pkgs;
            }
          )
        ];
      };

      pkgsStable = import nixpkgs-stable {
        inherit system;
        config = nixpkgsConfig;
        overlays = [
          (_final: prev: {
            # OpenLDAP: test017-syncreplication-refresh is a known flaky test that
            # fails intermittently due to timing in sync replication checks.
            # Pulled in by bottles as a transitive dependency.
            openldap = prev.openldap.overrideAttrs (_: {
              doCheck = false;
            });
          })
        ];
      };

      # Rooted Android emulator lab for pi-re (home/ai/pi-re). Mirrors the
      # upstream lab settings this module was vendored from.
      androidLab = {
        acceptLicense = true;
        apiLevel = "35";
        imageType = "google_apis";
        abi = "x86_64";
        avdName = "pi-re-api35";
        port = 5580;
        cores = 4;
        memoryMiB = 4096;
        bootTimeoutSeconds = 180;
        gpuMode = "swangle";
        hardwareVideoDecoder = false;
        display = {
          width = 720;
          height = 1600;
          density = 320;
        };
        proxyPort = 8089;
      };
      # Built from the stable channel: the toolchain pins SDK components and
      # a Frida 17.5.1 server that unstable (Frida 17.19) no longer matches.
      androidTools = import ./packages/android-re-toolchain {
        pkgs = pkgsStable;
        inherit androidLab;
      };
      # Pinned REA static-analysis stack consumed by home/ai/pi-re.
      reaTools = import ./packages/rea { inherit pkgs; };
      openDesignPackage = pkgs.callPackage ./packages/open-design {
        # Reuse the configured browser instead of downloading a render binary.
        browser = pkgs.google-chrome;
      };
      # Prebuilt ThinkRail desktop release payload (see packages/thinkrail).
      thinkrailPackage = pkgs.callPackage ./packages/thinkrail { };
      # Xiaomi MiMo Desktop AI assistant, official .deb (see packages/mimo).
      mimoPackage = pkgs.callPackage ./packages/mimo { };
      # Herdr desktop terminal + herdr-core backend (see packages/herdr-app).
      # Distinct from the unrelated `herdr` CLI that aiPackages (llm-agents) ships.
      herdrAppPackage = pkgs.callPackage ./packages/herdr-app { };

      makeSystem =
        { hostname, stateVersion }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = {
            inherit
              inputs
              stateVersion
              hostname
              user
              pkgsStable
              constants
              ;
          };
          modules = [
            ./hosts/${hostname}/configuration.nix
            inputs.noctalia-greeter.nixosModules.default
          ];
        };

      makeHome =
        { hostname }:
        home-manager.lib.homeManagerConfiguration {
          inherit pkgs;
          extraSpecialArgs = {
            inherit
              inputs
              homeStateVersion
              user
              pkgsStable
              system
              hostname
              constants
              ;
            # TEMPORARY zcode 4.1.2 pin: llm-agents still packages 4.0.0 and
            # its updater only sees the version advertised on zcode.z.ai/en,
            # even though 4.1.2 binaries are live on the CDN.
            # Remove once llm-agents' zcode is >= 4.1.2.
            aiPackages = inputs.llm-agents.packages.${system} // {
              zcode = inputs.llm-agents.packages.${system}.zcode.overrideAttrs (old: rec {
                version = "4.1.2";
                src = pkgs.fetchurl {
                  url = "https://cdn-zcode.z.ai/zcode/electron/releases/${version}/linux-x64/ZCode-${version}-linux-x64.deb";
                  hash = "sha256-ZJm9jSbqh8qTcrPmj9US8P1R/SEOPu+XmmDlycVcnzQ=";
                };
              });
            };
            # Consumed by home/ai/pi and home/ai/pi-re (vendored from an upstream layout
            # that passes a `setup` attrset to Home Manager modules).
            setup = {
              inherit androidLab;
              # Search backend is independent of Pi's selected chat model/provider.
              pi.webSearch = {
                provider = "agy";
                model = "gemini-3.8-flash-low";
              };
              # Read-only research workers; runtime RE jobs retain their separate limits.
              pi.research = {
                maxConcurrent = 4;
                defaultTimeoutSeconds = 600;
                maxTimeoutSeconds = 1800;
              };
            };
            inherit
              androidTools
              reaTools
              openDesignPackage
              thinkrailPackage
              mimoPackage
              herdrAppPackage
              ;
            inherit (inputs)
              mattPocockSkills
              chromeDevToolsMcp
              uiUxProMaxSkills
              karpathySkills
              ubModeSkills
              ;
          };
          modules = [
            ./home/home.nix
            inputs.stylix.homeModules.stylix
            inputs.niri.homeModules.config
            inputs.noctalia.homeModules.default
          ];
        };

      # Single source of truth — edit hosts/_inventory.nix to add/remove hosts.
      hosts = import ./hosts/_inventory.nix;
      # Pi profile executables resolve from the first inventoried host's Home
      # Manager configuration (upstream exposes them from its desktop profile).
      primaryHome = makeHome { inherit ((builtins.head hosts)) hostname; };
      piProfile =
        name:
        nixpkgs.lib.findFirst (package: nixpkgs.lib.getName package == name)
          (throw "The selected Home Manager profile does not provide ${name}")
          primaryHome.config.home.packages;
    in
    {
      packages.${system} = {
        agent-reach = pkgs.callPackage ./packages/agent-reach { };
        opencli = pkgs.callPackage ./packages/agent-reach/opencli.nix { };
        thinkrail = pkgs.callPackage ./packages/thinkrail { };
        mimo = pkgs.callPackage ./packages/mimo { };
        herdr-app = herdrAppPackage;
        open-design = openDesignPackage;
        pi-base = piProfile "pi-base";
        pi-coding = piProfile "pi-coding";
        pi-re = piProfile "pi-re";
      };

      nixosConfigurations = nixpkgs.lib.foldl' (
        configs: host:
        configs // { "${host.hostname}" = makeSystem { inherit (host) hostname stateVersion; }; }
      ) { } hosts;

      homeConfigurations = nixpkgs.lib.foldl' (
        configs: host: configs // { "${user}@${host.hostname}" = makeHome { inherit (host) hostname; }; }
      ) { } hosts;
    };
}
