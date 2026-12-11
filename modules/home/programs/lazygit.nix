let
  palette = import ../../../lib/palette.nix;
in {
  programs.lazygit = {
    enable = true;
    enableFishIntegration = true;
    settings.gui.theme = {
      activeBorderColor = [palette.pine "bold"];
      inactiveBorderColor = [palette.muted];
      searchingActiveBorderColor = [palette.rose "bold"];
      optionsTextColor = [palette.foam];
      selectedLineBgColor = [palette.pine];
      inactiveViewSelectedLineBgColor = [palette.overlay "bold"];
      cherryPickedCommitFgColor = [palette.surface];
      cherryPickedCommitBgColor = [palette.rose];
      markedBaseCommitFgColor = [palette.foam];
      markedBaseCommitBgColor = [palette.gold];
      unstagedChangesColor = [palette.love];
      defaultFgColor = [palette.text];
    };
  };
}
