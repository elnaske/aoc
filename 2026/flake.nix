{
  description = "Advent of Code 2026";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
  };

  outputs =
    { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
    in
    {
      devShells.${system} = with pkgs; {
        default = pkgs.mkShell {
          packages = [
            # Rust
            rustc
            cargo
            clippy
            rust-analyzer
            rustfmt

            # Python
            python3
            uv
            ruff
            ty

            # C
            gcc
            gnumake
            clang-tools

            # Go
            go
            gopls
            gofumpt

            # Zig (TODO: pin zls to same version as compiler)
            zig
            zls
            ziglint

            # Haskell
            ghc
            haskell-language-server
            ormolu

            # OCaml
            ocaml
            ocamlPackages.ocaml-lsp

            # Scheme
            mitscheme

            # Ada
            gnat

            # Lua
            lua
            lua-language-server
            stylua

            # D
            dmd
            serve-d
            dformat

            # HolyC
            # No nixpkgs for HolyC :(
          ];
        };
      };
    };
}
