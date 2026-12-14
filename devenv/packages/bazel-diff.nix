{ stdenvNoCC, fetchurl }:
let
  binaries = {
    x86_64-linux = {
      asset = "linux-amd64";
      hash = "sha256-JxqRgGROsaQA+qUDJCb4rQHjdYdNEN+KoIZg+RFYUxQ=";
    };
    aarch64-linux = {
      asset = "linux-arm64";
      hash = "sha256-zCY/WwTdDnifBS89GFBIPaPurPq2MXKQPYe+OwR4Z0g=";
    };
    aarch64-darwin = {
      asset = "macos-arm64";
      hash = "sha256-7oPYVFDG4VlT3WGg1CzgrrU0R7Z4zsve0Pm9U7OZET0=";
    };
  };
  binary = binaries.${stdenvNoCC.hostPlatform.system};
in
stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "bazel-diff";
  version = "83.0.0";

  src = fetchurl {
    url = "https://github.com/Tinder/bazel-diff/releases/download/v${finalAttrs.version}/bazel-diff-rust-${binary.asset}";
    inherit (binary) hash;
  };

  dontUnpack = true;
  installPhase = ''
    runHook preInstall
    install -Dm755 "$src" "$out/bin/bazel-diff"
    runHook postInstall
  '';

  meta.platforms = builtins.attrNames binaries;
})
