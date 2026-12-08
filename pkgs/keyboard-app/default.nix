{
  lib,
  rustPlatform,
  src,
  cargo-tauri,
  nodejs_24,
  pnpm_12,
  pnpmConfigHook,
  fetchPnpmDeps,
  pkg-config,
  wrapGAppsHook4,
  glib-networking,
  libayatana-appindicator,
  webkitgtk_4_1,
}:

rustPlatform.buildRustPackage (finalAttrs: {
  pname = "keyboard-app";
  version = (lib.importTOML "${src}/src-tauri/Cargo.toml").package.version;
  inherit src;

  cargoRoot = "src-tauri";
  buildAndTestSubdir = "src-tauri";
  cargoLock.lockFile = "${src}/src-tauri/Cargo.lock";

  # When bumping the tag changes pnpm-lock.yaml (or nixpkgs changes the fetcher),
  # set this to lib.fakeHash, rebuild, and paste in the hash from the error.
  pnpmDeps = fetchPnpmDeps {
    inherit (finalAttrs) pname version src;
    pnpm = pnpm_12;
    fetcherVersion = 5;
    # this hash is awkward to use because of pnpm nix support being poorer than npm nix support
    hash = "sha256-ilmR6xfOwkiVDB3bCvavEDvZaJVEot08VmhKBWCEjzo=";
  };

  nativeBuildInputs = [
    cargo-tauri.hook
    nodejs_24
    pnpm_12
    pnpmConfigHook
    pkg-config
    wrapGAppsHook4
  ];

  buildInputs = [
    glib-networking
    libayatana-appindicator
    webkitgtk_4_1
  ];

  # The tray icon library is loaded at runtime by name, so give it a full path.
  postPatch = ''
    substituteInPlace $cargoDepsCopy/libappindicator-sys-*/src/lib.rs \
      --replace-fail "libayatana-appindicator3.so.1" "${libayatana-appindicator}/lib/libayatana-appindicator3.so.1"
  '';

  doCheck = false; # There are no Rust tests.

  meta = {
    description = "Cross-platform on-screen keyboard for different languages";
    homepage = "https://github.com/occamist/keyboard-app";
    license = lib.licenses.mit;
    mainProgram = "keyboard-app";
    platforms = lib.platforms.linux;
  };
})
