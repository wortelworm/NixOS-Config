{pkgs, ...}: {
  imports = [
    ./yazi.nix
  ];

  # Nushell is so much nicer than bash!
  # But for most interactive use I'm gonna go to fish.
  # Actually, why does fish feel quicker than nushell?
  programs.nushell = {
    enable = true;
    configFile.source = ./config.nu;
  };

  # Mostly complementary to fish
  home.packages = with pkgs; [
    xh
    dua
  ];

  # TODO: find a good way of having a terminal with helix?
  programs.zellij.enable = true;
}
