{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.onedrive;
in {
  # Should really be moving everything to syncthing...
  options.wortel.onedrive = {
    enable = lib.mkEnableOption "onedrive together with 's' script for syncing both folders";
  };

  config = lib.mkIf cfg.enable {
    # Do manual sync using `onedrive --sync --confdir="~/.config/.."`
    # Start continual sync using `onedrive --monitor --confdir=..`
    packages = with pkgs; [
      onedrive
      (writeShellScriptBin "s" ''
        onedrive --confdir="${config.xdg.config.directory}/onedrive/personal" --sync
        onedrive --confdir="${config.xdg.config.directory}/onedrive/uni" --sync
      '')
    ];

    xdg.config.files = let
      generateConfig = lib.generators.toKeyValue {
        mkKeyValue = name: value: ''${name} = "${value}"'';
      };
    in {
      "onedrive/uni/config".text = generateConfig {
        sync_dir = "~/Onedrive-uni";
      };
      "onedrive/personal/config".text = generateConfig {
        sync_dir = "~/Onedrive-personal";
      };
    };
  };
}
