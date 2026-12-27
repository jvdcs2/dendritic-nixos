{inputs, ...}: {
  flake.modules.nixos.feature-shime = {system, ...}: {
    environment.systemPackages = [
      inputs.nur.legacyPackages.${system}.repos.claymorwan.shimelinux
    ];
  };
}
