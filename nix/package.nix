{
  lib,
  stdenv,
  fetchPnpmDeps,
  nodejs,
  pnpm_10,
  pnpmConfigHook,
  makeWrapper,
  src,
}: let
  packageJson = lib.importJSON (src + "/package.json");
in
  stdenv.mkDerivation (finalAttrs: {
    pname = "difit";
    version = packageJson.version;

    src = lib.cleanSourceWith {
      src = src;
      filter = path: type: let
        baseName = baseNameOf (toString path);
      in
        !(builtins.elem baseName [
          "node_modules"
          "dist"
          "result"
          ".direnv"
          ".claude"
          ".codex"
          ".playwright-mcp"
          ".github"
          "performance-results"
        ]);
    };

    nativeBuildInputs = [
      nodejs
      pnpm_10
      pnpmConfigHook
      makeWrapper
    ];

    pnpmDeps = fetchPnpmDeps {
      inherit (finalAttrs) pname version src;
      hash = "sha256-8d8c40bExfWMQNiTcNOw1qylESTjwkxVlm/lkFRERb0=";
      fetcherVersion = 3;
    };

    buildPhase = ''
      runHook preBuild
      pnpm run build
      runHook postBuild
    '';

    installPhase = ''
      runHook preInstall

      mkdir -p $out/lib/difit
      mkdir -p $out/bin

      cp -r dist/ $out/lib/difit/
      cp -r node_modules/ $out/lib/difit/
      cp -r packages/ $out/lib/difit/
      cp package.json $out/lib/difit/

      makeWrapper ${nodejs}/bin/node $out/bin/difit \
        --add-flags "$out/lib/difit/dist/cli/index.js"

      runHook postInstall
    '';

    meta = {
      description = "CLI tool to view git diffs in a GitHub-style web UI";
      homepage = "https://github.com/yoshiko-pg/difit";
      license = lib.licenses.mit;
      platforms = lib.platforms.all;
      mainProgram = "difit";
    };
  })
