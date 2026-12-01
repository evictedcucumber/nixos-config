{
  inputs,
  lib,
  pkgs,
  username,
  ...
}: {
  imports = [inputs.nixos-wsl.nixosModules.default];

  # :: WSL {
  wsl = {
    enable = true;
    wslConf = {
      interop.appendWindowsPath = lib.mkDefault false;
      # systemd-resolved owns resolv.conf for DNS-over-TLS.
      network.generateResolvConf = false;
    };
    defaultUser = "${username}";
    interop.register = true;
  };
  # :: }

  # :: SERVICES {
  services.fstrim = {
    enable = true;
    interval = "hourly";
  };
  # :: }

  # :: ENVIRONMENT {
  environment.systemPackages = with pkgs; [
    xclip
    xsel
    wsl-open
    # `wslu` (which provided `wslview`) was removed from nixpkgs; this shim
    # gives `vim.ui.open()` (and anything else looking for `wslview`) a
    # binary under the name it actually checks for.
    (writeShellScriptBin "wslview" ''exec ${wsl-open}/bin/wsl-open "$@"'')
  ];
  # :: }
}
