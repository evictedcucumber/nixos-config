{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}: let
  mkSymlink = link: (import ../../../lib/mkSymlink.nix) link config;

  yubikeyToggle = pkgs.writeShellApplication {
    name = "yubikey_toggle";
    runtimeInputs = [pkgs.jq];
    text = builtins.readFile ../../../config/scripts/yubikey_toggle.sh;
  };
in {
  programs.fish = {
    enable = true;
    functions = lib.mkIf (osConfig.wsl.enable or false) {
      yubikey = {
        description = "Toggle the YubiKey between Windows and WSL";
        body = "${lib.getExe yubikeyToggle} $argv";
      };
    };
    loginShellInit = ''
      if test "$TERM" != "tmux-256color"
        fastfetch
      end
    '';
    shellInit = ''
      set -g fish_greeting ""
    '';
    shellAbbrs = {
      v = "nvim";
      cat = "bat";
      catp = "bat -p";
      grep = "rg";
      find = "fd";
      ls = "eza";
      la = "eza -l -h --no-time --group";
      lt = "eza -T -I='.git'";
      "z-" = "z -";
      "z.." = "z ..";
    };
    interactiveShellInit = ''
      fish_config theme choose "Rosé Pine"

      bind \cf y
      bind \cj down-or-search
      bind \ck up-or-search
    '';
  };

  xdg.configFile."fish/themes".source = mkSymlink "shells/fish/themes";
}
