{pkgs, ...}: {
  imports = [
    ../../modules/home/profiles/dev.nix
    ../../modules/home/profiles/desktop.nix
  ];

  home.packages = [pkgs.claude-code];

  # :: ME {
  me.git.signingKey = "CB029F0E386B37C7";
  # :: }
}
