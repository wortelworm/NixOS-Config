{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.gui;
in {
  # Currently missing:
  # - firefox, which I don't yet know how to configure manually.
  #   Probably want to switch to librefox anyways.
  #
  # - kde plasma, which also seems to be very complicated.
  #   Maybe using some kind of flake
  options.wortel.gui = {
    enable = lib.mkEnableOption "default set of gui programs and configuration";
  };

  imports = [
    ./luciole.nix
    ./kitty.nix
    ./zathura.nix
  ];

  config = lib.mkIf cfg.enable {
    wortel.gui = lib.mkDefault {
      luciole.enable = true;
      kitty.enable = true;
      zathura.enable = true;
    };

    # Misc things without a proper home
    packages = with pkgs; [
      thunderbird
      remmina
      signal-desktop

      # Do I really need these?
      vlc
      chromium
    ];
  };
}
