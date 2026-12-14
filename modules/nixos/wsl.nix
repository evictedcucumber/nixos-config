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
    defaultUser = username;
    interop.register = true;
  };
  # :: }

  # :: SERVICES {
  services = {
    fstrim = {
      enable = true;
      interval = "hourly";
    };
    # nixos-wsl turns udev off; without its rules a usbipd-attached YubiKey's
    # hidraw stays root-only and FIDO2 ssh fails with "device not found".
    udev.enable = true;
  };
  # :: }

  # :: ENVIRONMENT {
  environment.systemPackages = with pkgs; [
    xclip
    xsel
    wsl-open
    # `wslu` (which provided `wslview`) was removed from nixpkgs; this shim
    # restores `wslview` for `vim.ui.open()` and anything else that looks for it.
    (writeShellScriptBin "wslview" ''exec ${wsl-open}/bin/wsl-open "$@"'')
  ];
  # :: }
}
