{
  config,
  pkgs,
  ...
}: {
  home = {
    packages = with pkgs; [nodejs_latest];

    file.".npmrc".text = ''
      prefix = ${config.xdg.dataHome}/npm
      cache = ${config.xdg.cacheHome}/npm
      ignore-scripts=true
    '';

    sessionPath = [
      "$XDG_DATA_HOME/npm/bin"
    ];
  };

  programs.yarn.enable = true;
}
