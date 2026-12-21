{
  description = "A Nix-flake-based development environment";
  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  outputs =
    inputs:
    let
      supportedSystems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];
      forEachSupportedSystem =
        f:
        inputs.nixpkgs.lib.genAttrs supportedSystems (
          system: f { pkgs = import inputs.nixpkgs { inherit system; }; }
        );
    in
    {
      devShells = forEachSupportedSystem (
        { pkgs }:
        {
          default = pkgs.mkShellNoCC {
            # The Nix packages installed in the dev environment.
            packages = with pkgs; [
              # --- common --- #
              sops # simple tool for managing secrets
              just # just a command runner
              cocogitto # conventional commit toolkit
              git-cliff # changelog generator
              bun # all-in-one js/ts toolkit
              typos # check misspelling
              zizmor # lint github actions
              prek # better pre-commit
              rumdl # markdown linter
              tombi # toml formatter and linter
              yq # yaml parser

              # --- automation --- #
              ansible # configuration as code
              molecule # ansible test framework
              opentofu # infrastructure as code
            ];
            # The shell script executed when the environment is activated.
            shellHook = /* sh */ ''
              # Print the last modified date of "flake.lock".
              git log -1 --format="%cd" --date=format:"%Y-%m-%d" -- flake.lock |
                awk '{printf "\"flake.lock\" last modified on: %s", $1}' &&
                echo " ($((($(date +%s) - $(git log -1 --format="%ct" -- flake.lock)) / 86400)) days ago)"
              # Install git hooks managed by prek.
              prek install --quiet
            '';
          };

          # This dev environment is used in CI ("nix develop .#test").
          test = pkgs.mkShell {
            packages = with pkgs; [
              ansible # configuration as code
              molecule # ansible test framework
            ];
          };

          # This dev environment is used in CI ("nix develop .#publish").
          publish = pkgs.mkShell {
            packages = with pkgs; [
              ansible # configuration as code
              yq # yaml parser
            ];
          };
        }
      );
    };
}
