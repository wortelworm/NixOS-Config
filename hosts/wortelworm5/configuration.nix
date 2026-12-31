# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).
{lib, ...}: {
  wortel = {
    hostname = "wortelworm5";

    nvidia.enable = true;
    kanata.enable = true;

    gui = true;
    cosmic = true;
    niri = true;

    games = true;

    self-hosting = {
      radicale = true;
      syncthing = true;
    };

    ensureInstalled.librariesWGPU = true;
  };

  hjem.users.wortelworm.wortel = {
    onedrive.enable = true;
    shell.enable = true;
    gui.enable = true;

    programming = {
      git.enable = true;
      editors = {
        helix = true;
        zed = true;
      };
      languages = {
        nix = true;
        rust = true;
        typst = true;
        python = true;
        cpp = true;
      };
    };
  };

  imports = [
    ./hardware-configuration.nix
    ../../modules
  ];

  # Trying to fix podman issues
  users.users.wortelworm = {
    subUidRanges = [
      {
        count = 65536;
        startUid = 100000;
      }
    ];

    subGidRanges = [
      {
        count = 65536;
        startGid = 100000;
      }
    ];
  };

  # Trying to fix build warnings
  users.groups.uinput.gid = lib.mkForce 990;
  users.users.polkituser.uid = lib.mkForce 998;
  users.users.systemd-coredump.uid = lib.mkForce 996;

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # version of default settings to use
  # CHECK RELEASE NOTES IF UPDATING
  system.stateVersion = "23.11"; # Did you read the comment?
}
