{
  lib,
  stdenv,
  fetchurl,
  unzip,
  autoPatchelfHook,
}:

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

  assets = {
    x86_64-linux = "opencode-linux-x64.tar.gz";
    aarch64-linux = "opencode-linux-arm64.tar.gz";
    x86_64-darwin = "opencode-darwin-x64.zip";
    aarch64-darwin = "opencode-darwin-arm64.zip";
  };

  system = stdenv.hostPlatform.system;
in
stdenv.mkDerivation {
  pname = "opencode";
  inherit version;

  src = fetchurl {
    url = "https://github.com/anomalyco/opencode/releases/download/v${version}/${assets.${system}}";
    hash = hashes.${system};
  };

  sourceRoot = ".";
  nativeBuildInputs = [ unzip ] ++ lib.optionals stdenv.hostPlatform.isLinux [ autoPatchelfHook ];
  buildInputs = lib.optionals stdenv.hostPlatform.isLinux [ stdenv.cc.cc.lib ];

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

  meta = {
    description = "AI coding agent built for the terminal";
    homepage = "https://opencode.ai";
    license = lib.licenses.mit;
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
    mainProgram = "opencode";
    platforms = builtins.attrNames hashes;
  };
}
