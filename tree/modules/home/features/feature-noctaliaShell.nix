{inputs, ...}: {
  flake.modules.homeManager.feature-noctaliaShell = {...}: {
    imports = [
      inputs.noctalia-shell.homeModules.default
    ];

    programs.noctalia = {
      enable = true;
      # Optional: enable the systemd user service (only enable in either NixOS or HM, not both)
      # systemd.enable = true;
    };
  };
}
