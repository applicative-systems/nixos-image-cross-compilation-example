{
  config,
  lib,
  modulesPath,
  ...
}:

{
  system.stateVersion = config.system.nixos.release;
  networking.hostName = "crosscomp-example";

  imports = [
    (modulesPath + "/profiles/minimal.nix")
    (modulesPath + "/profiles/perlless.nix")
    ./image.nix
  ];

  system.disableInstallerTools = true;
  programs.nano.enable = false;
  programs.fuse.enable = false;
  security.sudo.enable = false;

  services.getty.helpLine = ''
    ███╗   ██╗██╗██╗  ██╗ ██████╗ █████╗ ██████╗ ███████╗███╗   ███╗██╗   ██╗
    ████╗  ██║██║╚██╗██╔╝██╔════╝██╔══██╗██╔══██╗██╔════╝████╗ ████║╚██╗ ██╔╝
    ██╔██╗ ██║██║ ╚███╔╝ ██║     ███████║██║  ██║█████╗  ██╔████╔██║ ╚████╔╝
    ██║╚██╗██║██║ ██╔██╗ ██║     ██╔══██║██║  ██║██╔══╝  ██║╚██╔╝██║  ╚██╔╝
    ██║ ╚████║██║██╔╝ ██╗╚██████╗██║  ██║██████╔╝███████╗██║ ╚═╝ ██║   ██║
    ╚═╝  ╚═══╝╚═╝╚═╝  ╚═╝ ╚═════╝╚═╝  ╚═╝╚═════╝ ╚══════╝╚═╝     ╚═╝   ╚═╝
  '';

  services.getty.autologinUser = "root";
  users.users.root.initialPassword = "";

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
