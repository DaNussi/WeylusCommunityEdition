{
  description = "Weylus Community Edition - Use your tablet as graphic tablet/touch screen";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
  };

  outputs =
    inputs@{ self, nixpkgs, flake-parts }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];

      perSystem =
        { pkgs, ... }:
        {
          packages = {
            weylus = pkgs.rustPlatform.buildRustPackage {
              pname = "weylus";
              version = "branch/main";

              src = ./.;

              buildInputs = [
                pkgs.ffmpeg
                pkgs.x264
              ]
              ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
                pkgs.dbus
                pkgs.libva
                pkgs.gst_all_1.gst-plugins-base
                pkgs.libxext
                pkgs.libxft
                pkgs.libxinerama
                pkgs.libxcursor
                pkgs.libxrender
                pkgs.libxfixes
                pkgs.libxtst
                pkgs.libxrandr
                pkgs.libxcomposite
                pkgs.libxi
                pkgs.libxv
                pkgs.pango
                pkgs.libdrm
                pkgs.wayland
                pkgs.libxkbcommon
              ];

              nativeBuildInputs = [
                pkgs.cmake
                pkgs.git
                pkgs.typescript
                pkgs.makeWrapper
              ]
              ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
                pkgs.pkg-config
                pkgs.autoconf
                pkgs.libtool
              ];

              cargoHash = "sha256-nLspVAoEq+Ogg2/Ay0km7lD6HPNLmxQELYJ5ESiUdXU=";

              cargoBuildFlags = [ "--features=ffmpeg-system" ];
              cargoTestFlags = [ "--features=ffmpeg-system" ];

              postFixup =
                let
                  GST_PLUGIN_PATH = pkgs.lib.makeSearchPathOutput "lib" "lib/gstreamer-1.0" [
                    pkgs.gst_all_1.gst-plugins-base
                    pkgs.pipewire
                  ];
                in
                pkgs.lib.optionalString pkgs.stdenv.hostPlatform.isLinux ''
                  wrapProgram $out/bin/weylus --prefix GST_PLUGIN_PATH : ${GST_PLUGIN_PATH}
                '';

              postInstall = ''
                install -vDm755 weylus.desktop $out/share/applications/weylus.desktop
              '';

              env = {
                NIX_CFLAGS_COMPILE = pkgs.lib.toString [
                  "-Wno-incompatible-pointer-types"
                ];
              };

              meta = {
                description = "Use your tablet as graphic tablet/touch screen on your computer";
                mainProgram = "weylus";
                homepage = "https://github.com/electronstudio/WeylusCommunityEdition";
                license = with pkgs.lib.licenses; [ agpl3Only ];
                maintainers = with pkgs.lib.maintainers; [ lom ];
              };
            };
            default = self.packages."${pkgs.stdenv.hostPlatform.system}".weylus;
          };
        };
    };
}