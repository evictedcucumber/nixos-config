# Client hardening that keeps desktops, gaming, VMs and dev tools working.
# On WSL the boot settings are inert (the Microsoft kernel is fixed); the sysctls apply.
{
  config,
  lib,
  pkgs,
  ...
}: {
  # :: BOOT {
  boot = {
    loader.systemd-boot.editor = false;
    kernelParams = [
      "slab_nomerge"
      "init_on_alloc=1"
      "page_alloc.shuffle=1"
      "randomize_kstack_offset=on"
    ];
    blacklistedKernelModules = [
      # Rarely used network protocols
      "dccp"
      "sctp"
      "rds"
      "tipc"
      # Rarely used filesystems
      "cramfs"
      "freevxfs"
      "jffs2"
      # FireWire allows DMA attacks
      "firewire-core"
    ];
    extraModprobeConfig = lib.concatMapStrings (m: "install ${m} ${pkgs.coreutils}/bin/false\n") config.boot.blacklistedKernelModules;
    kernel.sysctl = {
      "kernel.kptr_restrict" = 2;
      "kernel.dmesg_restrict" = 1;
      "kernel.kexec_load_disabled" = 1;
      "kernel.unprivileged_bpf_disabled" = 1;
      "net.core.bpf_jit_harden" = 2;
      "fs.protected_fifos" = 2;
      "fs.protected_regular" = 2;
      "fs.suid_dumpable" = 0;
      "net.ipv4.conf.all.accept_redirects" = 0;
      "net.ipv4.conf.default.accept_redirects" = 0;
      "net.ipv4.conf.all.send_redirects" = 0;
      "net.ipv4.conf.default.send_redirects" = 0;
      "net.ipv6.conf.all.accept_redirects" = 0;
      "net.ipv6.conf.default.accept_redirects" = 0;
      "net.ipv4.tcp_rfc1337" = 1;
      "kernel.yama.ptrace_scope" = 1;
    };
  };
  # :: }

  # :: SECURITY {
  security.sudo.execWheelOnly = true;
  # :: }

  # :: NIX {
  nix.settings.allowed-users = ["@wheel"];
  # :: }
}
