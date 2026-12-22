{
  description = "DavidDudsonPC NixOS configuration";

  inputs = {
    # nixos-unstable only advances once Hydra has built the big packages, so
    # chromium and friends come from the binary cache. nixos-unstable-small
    # runs ahead of the cache and forced a from-source chromium build.
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    # claude-code only: its package is reused, but the release manifest is ours
    # (pkgs/claude-code), so the version never waits on nixpkgs. Refresh with
    # pkgs/claude-code/update.sh.
    nixpkgs-claude.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Private repo: git+ssh uses the SSH key, github: would need an API token.
    overbridge = {
      url = "git+ssh://git@github.com/DavidDudson/overbridge";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nixpkgs-claude,
      home-manager,
      fenix,
      overbridge,
      ...
    }:
    {
      # Offline: the pinned release prints `unrecognized_model` for a model id
      # or alias it does not know, before it checks login.
      checks.x86_64-linux.claude-model =
        let
          pkgs = nixpkgs.legacyPackages.x86_64-linux;
          claude =
            (import nixpkgs-claude {
              system = "x86_64-linux";
              config.allowUnfree = true;
            }).claude-code.override
              { manifest = nixpkgs.lib.importJSON ./pkgs/claude-code/manifest.zst.json; };
        in
        pkgs.runCommand "claude-model-recognised" { } ''
          export HOME=$(mktemp -d)
          result=$(${claude}/bin/claude --model ${import ./home/mcp/claude-model.nix} -p hi 2>&1 || true)
          if echo "$result" | grep -q unrecognized_model; then
            echo "pinned claude-code rejects the model setting:" >&2
            echo "$result" >&2
            exit 1
          fi
          touch $out
        '';

      nixosConfigurations.DavidDudsonPC = nixpkgs.lib.nixosSystem {
        specialArgs = {
          inherit fenix;
        };
        modules = [
          ./configuration.nix
          {
            nixpkgs.overlays = [
              (final: _prev: {
                claude-code =
                  (import nixpkgs-claude {
                    inherit (final.stdenv.hostPlatform) system;
                    config.allowUnfree = true;
                  }).claude-code.override
                    { manifest = nixpkgs.lib.importJSON ./pkgs/claude-code/manifest.zst.json; };
              })
            ];
          }
          home-manager.nixosModules.home-manager
          {
            home-manager.extraSpecialArgs = {
              inherit overbridge;
            };
          }
        ];
      };
    };
}
