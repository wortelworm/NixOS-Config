{
  config,
  lib,
  ...
}: {
  options.wortel.nvidia = {
    enable = lib.mkEnableOption "Nvidia GPU drivers etc FOR WORTELWORM5 ONLY";
  };

  # see: https://wiki.nixos.org/wiki/NVIDIA
  # Specifically made for wortelworm5
  config = lib.mkIf config.wortel.nvidia.enable {
    assertions = [
      {
        assertion = config.wortel.hostname == "wortelworm5";
        message = "Wortel's nvidia module is made only for host wortelworm5";
      }
    ];

    # Load nvidia driver for Xorg and Wayland
    services.xserver.videoDrivers = ["nvidia"];

    hardware.graphics.enable = true;
    hardware.nvidia = {
      # Fixed some kernel panics for me
      open = true;

      prime = {
        # offload is better for battery than sync, so I will use this for now
        offload = {
          enable = true;
          enableOffloadCmd = true;
        };

        # use command line tool `nix shell nixpkgs#pciutils -c lspci -d ::03xx` to find out these addresses
        # make sure to convert them to correct format and decimal!
        nvidiaBusId = "PCI:1:0:0";
        amdgpuBusId = "PCI:4:0:0";
      };

      # What could I even use this for?
      nvidiaSettings = false;
    };
  };
}
