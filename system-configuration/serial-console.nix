{ config, lib, pkgs, ... }:
{
  # Get the official console modules out of our way as much as possible.
  console.enable = false;

  # Tell the kernel to put the console exclusively on ttyS0.
  # Suppress all attempts to set up virtual consoles.
  boot.kernelParams = [
    "console=ttyS0,115200n8"
    "systemd.mask=systemd-vconsole-setup.service"
  ];

  # Enable the getty targets and the serial-getty service template,
  # but not any of the other getty service templates.
  systemd.additionalUpstreamSystemUnits = [
    "getty.target"
    "getty-pre.target"
    "serial-getty@.service"
  ];

  # The upstream ExecStart would be fine except that it hardcodes
  # /sbin/agetty and (implicitly) /bin/login.  This replicates the
  # entire thing because I don't feel like trying to find a more
  # elegant way to handle it.  Note that the last argument, "${TERM}",
  # needs to *not* be shell quoted.
  systemd.services."serial-getty@" = {
    restartIfChanged = false;
    serviceConfig.ExecStart = [
      # instead of the default,
      ""
      # use this:
      ((lib.escapeShellArgs [
        (lib.getExe' pkgs.util-linux "agetty")
        "--login-program"
        (lib.getExe' pkgs.shadow "login")
        "-o" "-- \\\\u"
        "--noreset" "--noclear" "--keep-baud" "115200,57600,38400,9600"
        "--" "-"
      ]) + " \${TERM}")
    ];
  };
}
