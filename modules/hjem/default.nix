{inputs, ...}: {
  imports = [
    inputs.hjem.nixosModules.default
  ];

  hjem.extraModules = [
    ./gui
    ./shell
    ./programming
  ];
}
