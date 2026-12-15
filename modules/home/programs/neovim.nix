{
  lib,
  config,
  pkgs,
  ...
}: {
  options.me.neovimConfigPath = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/repos/neovim-config";
    description = "Where the Neovim config repo is cloned.";
  };

  config = {
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      # home-manager owns ~/.config/nvim/init.lua, so the config lives in ~/.config/neovim.
      extraWrapperArgs = ["--set-default" "NVIM_APPNAME" "neovim"];
    };

    xdg.configFile."neovim".source = config.lib.file.mkOutOfStoreSymlink config.me.neovimConfigPath;
    home.activation.mePathCheckNeovim = import ../../../lib/mkPathCheck.nix {inherit lib config;} {
      option = "me.neovimConfigPath";
      path = config.me.neovimConfigPath;
    };

    home.sessionPath = [
      "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter"
    ];
  };
}
