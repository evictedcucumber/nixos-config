{
  lib,
  pkgs,
  ...
}: let
  yubikeyToggle = pkgs.writeShellApplication {
    name = "yubikey_toggle";
    runtimeInputs = [pkgs.jq];
    text = builtins.readFile ../../config/scripts/yubikey_toggle.sh;
  };
in {
  imports = [../../modules/home/profiles/dev.nix];

  home.packages = [pkgs.claude-code];

  # :: FISH {
  programs.fish.functions.yubikey = {
    description = "Toggle the YubiKey between Windows and WSL";
    body = "${lib.getExe yubikeyToggle} $argv";
  };
  # :: }

  # :: ME {
  me = {
    git.signingKey = "440DB3144C3649BA";
    ssh.extraConfig = {
      "tcyclops.homelab.zezura.cc" = {
        hostName = "10.0.0.2";
        identitiesOnly = "yes";
        identityFile = "~/.ssh/ansible-control-node.key";
        user = "root";
      };
    };
  };
  # :: }
}
