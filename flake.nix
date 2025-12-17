{
  description = "NixOS image cross-compilation example";

  inputs.nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

  outputs =
    inputs:
    let
      inherit (inputs.nixpkgs) lib;

      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "aarch64-darwin"
      ];

      forEachSystem = lib.genAttrs systems;
    in
    {
      packages = forEachSystem (
        system:
        let
          # all these images build on macOS, too.
          # macOS however needs linux-builder setup:
          # https://nixcademy.com/posts/macos-linux-builder/
          linuxSystem = builtins.replaceStrings [ "darwin" ] [ "linux" ] system;
        in
        {
          image-x86_64 =
            (inputs.self.nixosConfigurations.image.extendModules {
              modules = [
                {
                  nixpkgs.buildPlatform = linuxSystem;
                  nixpkgs.hostPlatform = "x86_64-linux";
                }
              ];
            }).config.system.build.image;
          image-aarch64 =
            (inputs.self.nixosConfigurations.image.extendModules {
              modules = [
                {
                  nixpkgs.buildPlatform = linuxSystem;
                  nixpkgs.hostPlatform = "aarch64-linux";
                }
              ];
            }).config.system.build.image;
        }
      );

      checks = inputs.self.packages;

      nixosConfigurations.image = inputs.nixpkgs.lib.nixosSystem {
        modules = [ ./system-configuration/configuration.nix ];
      };
    };
}
