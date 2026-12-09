{
  description = "Development toolchain for the plugin marketplace";

  inputs.nixpkgs.url = "tarball+https://releases.nixos.org/nixpkgs/nixpkgs-26.11pre1126808.619c39f6eac5/nixexprs.tar.zst";

  outputs =
    { nixpkgs, ... }:
    let
      lib = nixpkgs.lib;
      pythonVersion = lib.strings.trim (builtins.readFile ./.python-version);
      pythonAttr = "python" + lib.concatStrings (lib.take 2 (lib.splitVersion pythonVersion));
    in
    {
      devShells = lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
          python = pkgs.${pythonAttr};
        in
        assert lib.assertMsg (
          python.version == pythonVersion || lib.hasPrefix "${pythonVersion}." python.version
        ) "The Nixpkgs pin provides Python ${python.version}. Select a pin that provides Python ${pythonVersion}.";
        {
          default = pkgs.mkShellNoCC {
            packages = [
              pkgs.bashInteractive
              pkgs.git
              pkgs.jq
              pkgs.perl
              pkgs.prettier
              pkgs.shellcheck
              pkgs.util-linux
              pkgs.uv
              python
            ];

            env = {
              UV_PYTHON = "${python}/bin/python3";
              UV_PYTHON_PREFERENCE = "only-system";
            };
          };
        }
      );
    };
}
