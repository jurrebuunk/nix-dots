{ ... }:

{
  boot.loader.systemd-boot = {
    enable = true;
    configurationLimit = 10;
    # Test RAM independently of Linux when investigating runtime corruption.
    memtest86.enable = true;
  };
  # Reserve physical addresses [6 GiB, 7 GiB); this is a workaround, not a
  # hardware repair. Keep the dollar sign literal in the kernel argument.
  boot.kernelParams = [ "memmap=1G$6G" ];

  boot.loader.efi.canTouchEfiVariables = true;
  boot.tmp.cleanOnBoot = true;
  swapDevices = [ { device = "/swapfile"; size = 8192; } ];
}
