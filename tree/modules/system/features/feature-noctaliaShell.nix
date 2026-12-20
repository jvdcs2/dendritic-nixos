{inputs, ...}: {
  flake.modules.nixos.feature-noctaliaShell = {...}: {
    imports = [
      inputs.noctalia-shell.nixosModules.default
    ];

    programs.noctalia = {
      enable = true;
      # Optional: enable the systemd user service
      systemd.enable = true;
    };
  };
}
