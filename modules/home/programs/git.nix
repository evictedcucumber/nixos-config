{
  lib,
  config,
  ...
}: {
  options.me.git.signingKey = lib.mkOption {
    type = lib.types.nullOr lib.types.str;
    default = null;
    description = "GPG key to sign commits and tags with.";
  };

  config = {
    programs.git = {
      enable = true;
      signing = lib.mkIf (config.me.git.signingKey != null) {
        key = config.me.git.signingKey;
        signByDefault = true;
      };
      settings = {
        user = {
          name = "Ethan";
          email = "95688781+evictedcucumber@users.noreply.github.com";
        };
        init.defaultBranch = "main";
        pull.rebase = true;
        push.autoSetupRemote = true;
        rebase.updateRefs = true;
        diff = {
          algorithm = "histogram";
          colorMoved = "plain";
          mnemonicPrefix = true;
        };
        commit.verbose = true;
        column.ui = "auto";
        rerere = {
          enabled = true;
          autoUpdate = true;
        };
      };
    };

    programs.gh.enable = true;
  };
}
