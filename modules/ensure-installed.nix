{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.wortel.ensureInstalled;
in {
  options.wortel.ensureInstalled = {
    defaultAll = lib.mkEnableOption "Set default to enabled for all options in this category";

    librariesWGPU = lib.mkEnableOption "Dynamicly linked libraries for web gpu";
    pythonMachineLearning = lib.mkEnableOption "Python libraries for machine learning stuff";
    cuda = lib.mkEnableOption "Gpu compute using cudatoolkit";
  };

  config = {
    wortel.ensureInstalled = lib.mkIf cfg.defaultAll {
      librariesWGPU = lib.mkDefault true;
      pythonMachineLearning = lib.mkDefault true;
      cuda = lib.mkDefault true;
    };

    # I'm unaware of any 'evaluate' function existing,
    # so instead just write the paths to a file
    environment.etc."wortel ensure installed.txt".text =
      ''
        # This file is just a hack needed because I cannot find an 'evaluate' function
      ''
      # Do I want to make seperate thing for additional bevy things?
      # I don't think bevy uses libGL btw
      + lib.optionalString cfg.librariesWGPU
      ''
        # Libraries for web GPU
        ${pkgs.libxkbcommon}
        ${pkgs.wayland}
        ${pkgs.libGL}
        ${pkgs.vulkan-loader}

      ''
      # 'ipython' is not strictly for machine learning, but the nvim plugin uses it
      # Also 'tqdm' is used by one of those notebooks
      + lib.optionalString cfg.pythonMachineLearning
      ''
        # Python libraries for machine learning
        ${pkgs.python312Packages.ipython}
        ${pkgs.python312Packages.matplotlib}
        ${pkgs.python312Packages.scikit-learn}
        ${pkgs.python312Packages.pandas}
        ${pkgs.python312Packages.tqdm}
        ${pkgs.python312Packages.torchvision}

      ''
      # This is about 4.5GiB for some reason
      + lib.optionalString cfg.cuda
      ''
        # Gpu compute using cuda
        ${pkgs.cudatoolkit}
        ${pkgs.linuxPackages.nvidia_x11}

      '';
  };
}
