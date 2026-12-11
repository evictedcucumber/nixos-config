{config, ...}: let
  mkSymlink = link: (import ../../../lib/mkSymlink.nix) link config;
in {
  programs.fish = {
    enable = true;
    loginShellInit = ''
      if status is-interactive; and test "$TERM" != "tmux-256color"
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
      lt = "eza -T -I .git";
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
