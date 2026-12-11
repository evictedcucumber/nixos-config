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

    # The config also needs rg and fd (cli profile) and tree-sitter, a C
    # compiler and rustfmt/rust-analyzer (dev profile).
    home.packages = with pkgs; [
      lua-language-server
      stylua
      nixd
      alejandra
      marksman
      prettierd
      vscode-extensions.vadimcn.vscode-lldb
      autotools-language-server
      mbake
      taplo
      yamlfix
      yaml-language-server
      powershell
      powershell-editor-services
      pyright
      ruff
      python3Packages.pylatexenc # latex2text, for render-markdown.nvim's LaTeX rendering
      trash-cli # system trash for snacks.nvim explorer deletes
      ansible-lint
      ansible-language-server
      bash-language-server
      texlab
    ];

    home.sessionPath = [
      "${pkgs.vscode-extensions.vadimcn.vscode-lldb}/share/vscode/extensions/vadimcn.vscode-lldb/adapter"
    ];
  };
}
