{
  config,
  lib,
  pkgs,
  ...
}: {
  options.wortel.kanata = {
    enable = lib.mkEnableOption "Kanata, keyboard layout custimization, replacing kmonad";
  };

  config = lib.mkIf config.wortel.kanata.enable {
    # Give the kanata systemd service access to nushell for the date typing command.
    systemd.services.kanata-regulars.path = [pkgs.nushell];

    services.kanata = {
      enable = true;

      # The 'cmd' is used to input current date.
      # It is perfectly safe here since I created the entire config myself.
      # On top of that, the kanata service created by nixos is also hardened.
      package = pkgs.kanata-with-cmd;

      # Intercept all devices with this config
      keyboards."regulars" = {
        # TODO: I'm not entirely happy with this just yet...
        # Is the navigation layer tab on a good spot?
        # Enter, backspace, delete, ..., using nav layer or chords?
        # home row reduce time?

        # For an overview of features, see:
        # https://jtroo.github.io/config.html
        #
        # Note that by pressing and holding Left Control, Space, Escape, kanata will exit
        # Restart using `systemctl start kanata-[keyboard name].service`
        extraDefCfg = ''
          process-unmapped-keys yes
          danger-enable-cmd yes
        '';

        config = ''
          (defalias
              type-date (cmd-output-keys nu -c "date now | format date '%Y-%m-%d' | split row ''' | skip 1 | str join ' ' | '(' + $in + ')'")
              grv-date (tap-hold-press 200 200 grv @type-date)

              tem (tap-hold-press 200 200 esc lmet)
              nav (layer-while-held navigation)

              qrt (layer-switch  qwerty)
              col (layer-switch colemak)
          )

          (defsrc
            esc
            grv  1    2    3    4    5    6    7    8    9    0    -    =    bspc
            tab  q    w    e    r    t    y    u    i    o    p    [    ]    \
            caps a    s    d    f    g    h    j    k    l    ;    '    ret
            lsft z    x    c    v    b    n    m    ,    .    /    rsft
            lctl lmet lalt           spc            ralt rmet cmp  rctl
          )

          (deflayer qwerty
            caps
            @grv-date 1 2  3    4    5    6    7    8    9    0    -    =    bspc
            tab  q    w    e    r    t    y    u    i    o    p    [    ]    \
            @tem a    s    d    f    g    h    j    k    l    ;    '    ret
            lsft z    x    c    v    b    n    m    ,    .    /    rsft
            lctl lmet lalt           spc            ralt rmet cmp  @col
          )

          (defalias
              aa (tap-hold 170 170 a lmet)
              rr (tap-hold 170 170 r lalt)
              ss (tap-hold 170 170 s lsft)
              tt (tap-hold 170 170 t lctl)

              nn (tap-hold 170 170 n rctl)
              ee (tap-hold 170 170 e rsft)
              ii (tap-hold 170 170 i ralt)
              oo (tap-hold 170 170 o rmet)
          )

          (deflayer colemak
            caps
            @grv-date 1 2  3    4    5    6    7    8    9    0    -    =    bspc
            tab  q    w    f    p    g    j    l    u    y    ;    [    ]    \
            esc  @aa  @rr  @ss  @tt  d    h    @nn  @ee  @ii  @oo  '    ret
            lsft z    x    c    v    b    k    m    ,    .    /    rsft
            lctl lmet @nav           spc            ralt rmet cmp  @qrt
          )

          (deflayer navigation
            _
            _    _    _    _    _    _    _    _    _    _    _    _    _    _
            _    _    _    _    _    _    home pgdn pgup end  _    _    _    _
            _    lmet lalt lsft lctl _    left down up  right tab  _    _
            _    _    _    _    _    _    _    _    _    _    _    _
            _    _    _              _              _    _    _    _
          )
        '';
      };
    };
  };
}
