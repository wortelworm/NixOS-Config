{lib, ...}: {
  imports = [
    ./hjem
    ./home-manager
    ./nixos
    ./overlays

    ./ensure-installed.nix
    ./unfree.nix
  ];

  options.wortel = {
    gui = lib.mkEnableOption "Enable graphical environment, otherwise only linux terminal";

    cosmic = lib.mkEnableOption "Cosmic desktop environment";
    niri = lib.mkEnableOption "Niri + noctalia setup";

    fingerprint = lib.mkEnableOption "Fingerprint reader drivers";

    games = lib.mkEnableOption "Game launchers";

    onedrive = lib.mkEnableOption "Manual sync for personal and uni onedrive";

    # TODO:
    # homelab services options
    # - This needs especially some attention
    # virtualisation settings
    # Rename this to 'services' instead of 'self-hosting'
    self-hosting = {
      # TODO: a bunch of stuffies :)
      #   homepage/glances/widgets
      #
      # Maybe also an global 'enable' option??
      immich = lib.mkEnableOption "Photo and video backup solution";

      radicale = lib.mkEnableOption "CalDAV and CardDAV server";

      syncthing = lib.mkEnableOption "Peer to peer file sync";
    };

    xdgAlternative = lib.mkEnableOption "Move all xdg folders to diffent location";

    hostname = lib.mkOption {
      type = lib.types.str;
      default = null;
      description = lib.mkDoc "Hostname";
    };

    flakePath = lib.mkOption {
      type = lib.types.str;
      default = "/home/wortelworm/Config-NixOS";
      description = lib.mdDoc "Absolute path to this repository's directory";
    };
  };

  config.nix.settings = {
    # Why are flakes and the new commands still experimental??
    experimental-features = ["nix-command" "flakes"];

    # Unfortunatly not enabled by default because of backwards compatibility
    use-xdg-base-directories = true;
  };
}
