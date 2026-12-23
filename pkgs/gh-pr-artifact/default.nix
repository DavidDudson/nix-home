# GitHub CLI extension for pull request artifacts. Not in nixpkgs, so this wraps
# the static release binary. Bump version and hash together.
{
  lib,
  stdenvNoCC,
  fetchurl,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "gh-pr-artifact";
  version = "0.5.1";

  src = fetchurl {
    url = "https://github.com/github/gh-pr-artifact/releases/download/v${finalAttrs.version}/linux-amd64";
    hash = "sha256-NtIwf7mR03Uutsh8z94ZESiOsg+qEGLP3F3BpimQ4SY=";
  };

  dontUnpack = true;

  # programs.gh.extensions links the package as an extension directory and gh
  # runs bin/<pname> from it.
  installPhase = ''
    runHook preInstall
    install -Dm755 $src $out/bin/gh-pr-artifact
    runHook postInstall
  '';

  meta = {
    description = "GitHub CLI extension for pull request artifacts";
    homepage = "https://github.com/github/gh-pr-artifact";
    license = lib.licenses.mit;
    mainProgram = "gh-pr-artifact";
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
})
