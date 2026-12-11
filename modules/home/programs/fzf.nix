let
  palette = import ../../../lib/palette.nix;
in {
  programs.fzf = {
    enable = true;
    # television owns Ctrl-R/Ctrl-T in fish; don't let fzf rebind them.
    enableFishIntegration = false;
    defaultOptions = [
      "--color=fg:${palette.subtle},bg:${palette.base},hl:${palette.rose}"
      "--color=fg+:${palette.text},bg+:${palette.overlay},hl+:${palette.rose}"
      "--color=border:${palette.highlightMed},header:${palette.pine},gutter:${palette.base}"
      "--color=spinner:${palette.gold},info:${palette.foam}"
      "--color=pointer:${palette.iris},marker:${palette.love},prompt:${palette.subtle}"
    ];
  };
}
