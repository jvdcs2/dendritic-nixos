{inputs, ...}: {
  flake.modules.homeManager.setting-zenAsDefaultBrowser = {system, ...}: {
    home.sessionVariables = let
      p = inputs.zen-browser-flake.packages.${system}.default;
    in {
      BROWSER = "${p}/bin/zen";
      DEFAULT_BROWSER = "${p}/bin/zen";
    };
  };
}
