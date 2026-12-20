{inputs, ...}: {
  flake.modules.nixos.feature-niri = {system, ...}: {
    environment.systemPackages = with inputs.xwayland-satellite.packages.${system}; [
      default
    ];

    programs.niri = {
      enable = true;
      package = inputs.niri.packages.${system}.default;
    };
  };
}
