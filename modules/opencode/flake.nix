{
  description = "OpenCode (AI coding agent) v2.6.6";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      # Bump this block for a new stable release.
      # Latest release: https://github.com/anomalyco/opencode/releases/latest
      version = "2.6.6";
      hashes = {
        x86_64-linux = "sha256-Zsk5UFovAxJK++RyUBvkGasSxBRYVjrgmTLIvGqlBy4=";
        aarch64-linux = "sha256-UDuWc+8tOP8KySUziLnrUaI519Ea8vyDiNmHLgpnu6I=";
        x86_64-darwin = "sha256-KkKFmeVQz9IrcKdhwW0GuD8+d/YP9uE2RX6b/zMTHKo=";
        aarch64-darwin = "sha256-u3Q5cukKgYNxxDLnB2ZGt/socrlMiz69MXF95MY2JT0=";
      };

      systems = builtins.attrNames hashes;
      forAllSystems = nixpkgs.lib.genAttrs systems;
      assets = {
        x86_64-linux = "opencode-linux-x64.tar.gz";
        aarch64-linux = "opencode-linux-arm64.tar.gz";
        x86_64-darwin = "opencode-darwin-x64.zip";
        aarch64-darwin = "opencode-darwin-arm64.zip";
      };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = import nixpkgs { inherit system; };
        in
        {
          default = pkgs.stdenv.mkDerivation {
            pname = "opencode";
            inherit version;

            src = pkgs.fetchurl {
              url = "https://github.com/anomalyco/opencode/releases/download/v${version}/${assets.${system}}";
              hash = hashes.${system};
            };

            sourceRoot = ".";
            nativeBuildInputs = [
              pkgs.unzip
            ]
            ++ pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [ pkgs.autoPatchelfHook ];
            buildInputs = pkgs.lib.optionals pkgs.stdenv.hostPlatform.isLinux [
              pkgs.stdenv.cc.cc.lib
            ];

            unpackPhase = ''
              if [[ "$src" == *.zip ]]; then
                unzip -q "$src"
              else
                tar -xzf "$src"
              fi
            '';

            dontBuild = true;
            dontStrip = true; # Bun-compiled single binary

            installPhase = ''
              install -Dm755 opencode $out/bin/opencode
            '';

            meta = with pkgs.lib; {
              description = "AI coding agent built for the terminal";
              homepage = "https://opencode.ai";
              license = licenses.mit;
              sourceProvenance = [ sourceTypes.binaryNativeCode ];
              mainProgram = "opencode";
              platforms = systems;
            };
          };
        }
      );

      apps = forAllSystems (system: {
        default = {
          type = "app";
          program = "${self.packages.${system}.default}/bin/opencode";
        };
      });
    };
}
