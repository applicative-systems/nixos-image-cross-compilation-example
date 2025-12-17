{
  modulesPath,
  pkgs,
  config,
  lib,
  ...
}:

{
  imports = [
    (modulesPath + "/image/repart.nix")
    (modulesPath + "/profiles/image-based-appliance.nix")
  ];

  # How to mount everything
  fileSystems =
    let
      configForLabel =
        _: label:
        let
          inherit (config.image.repart.partitions.${label}) repartConfig;
        in
        {
          device = "/dev/disk/by-partlabel/${repartConfig.Label}";
          fsType = repartConfig.Format;
        };
    in
    builtins.mapAttrs configForLabel {
      "/" = "root";
      "/boot" = "esp";
      "/nix/store" = "nix-store";
    };

  image.repart =
    let
      inherit (pkgs.stdenv.hostPlatform) efiArch;
      size = "1G";
    in
    {
      name = "crosscompilation-image-example";

      partitions = {
        esp = {
          contents = {
            "/EFI/BOOT/BOOT${lib.toUpper efiArch}.EFI".source =
              "${pkgs.systemd}/lib/systemd/boot/efi/systemd-boot${efiArch}.efi";

            "/EFI/Linux/${config.system.boot.loader.ukiFile}".source =
              "${config.system.build.uki}/${config.system.boot.loader.ukiFile}";
          };
          repartConfig = {
            Type = "esp";
            Label = "boot";
            Format = "vfat";
            SizeMinBytes = "200M";
          };
        };
        nix-store = {
          storePaths = [ config.system.build.toplevel ];
          nixStorePrefix = "/";
          repartConfig = {
            Type = "linux-generic";
            Label = "nix-store";
            Minimize = "off";
            SizeMinBytes = size;
            SizeMaxBytes = size;
            Format = "squashfs";
            ReadOnly = "yes";
          };
        };

        root.repartConfig = {
          Type = "root";
          Format = "ext4";
          Label = "root";
          Minimize = "off";

          SizeMinBytes = "5G";
          SizeMaxBytes = "5G";
        };
      };
    };
}
