# Out-of-store symlink to `config/<link>` in the flake clone: `mkSymlink link config` (config = the home-manager config).
link: config: config.lib.file.mkOutOfStoreSymlink "${config.me.flakePath}/config/${link}"
