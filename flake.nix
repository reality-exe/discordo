{
  description = "Discordo";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs = {
    nixpkgs,
    flake-utils,
    ...
  }:
    flake-utils.lib.eachDefaultSystem (
      system: let
        pkgs = nixpkgs.legacyPackages.${system};

        nativeBuildInputs = with pkgs; [
          go
          gopls
        ];
        buildInputs = with pkgs; [
          libx11
          makeWrapper
        ];
      in {
        devShells.default = pkgs.mkShell {inherit nativeBuildInputs buildInputs;};

        packages.default = pkgs.buildGoModule {
          name = "discordo";
          src = ./.;

          vendorHash = "sha256-drkGDiDbrHG265CFCmtBYsAd2O38XJJve8RHVTH7TSs=";

          env.CGO_ENABLED = true;

          ldflags = [
            "-s"
          ];

          postInstall = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux ''
            wrapProgram $out/bin/discordo \
              --prefix PATH:${
              pkgs.lib.getBin pkgs.wl-clipboard
            }
          '';

          passthru.updateScript = pkgs.nix-nix-update-script {
            extraArgs = ["--version=branch"];
          };

          meta = {
            description = "Lightweight, secure, and feature-rich Discord terminal client";
            mainProgram = "discordo";
          };

          inherit buildInputs;
        };
      }
    );
}
