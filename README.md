# nixos-config

My personal NixOS + Home Manager configuration, managed as a single flake across all my machines.

## Features

- One flake for every host, with shared NixOS and Home Manager modules.
- Home Manager profiles: `cli`, `dev` and `desktop`.
- Dotfiles and the Neovim config are symlinked from their clones, so edits apply without a rebuild.
- Installer ISO for the bare-metal host and `.wsl` images for the WSL hosts.

| Host      | Type              | Notes                                                   |
| --------- | ----------------- | ------------------------------------------------------- |
| `seamoth` | Bare-metal laptop | LUKS + btrfs/snapper, Hyprland, gaming (Steam), libvirt |
| `snowfox` | WSL               | Personal WSL machine                                    |
| `tadpole` | WSL               | Work WSL machine, Visual Studio SSH host entry          |

## Setup

Clone this repo to `~/repos/nixos-config` and the Neovim config to `~/repos/neovim-config`, or set
`me.flakePath` and `me.neovimConfigPath` to where they live. Home Manager activation fails naming
the option if a clone is missing.

## Usage

```bash
just switch [host]  # rebuild and switch (default: this host)
just build [host]   # build without switching
```

Run `just --list` for all recipes.

To add a host, create `hosts/<name>/default.nix` and `hosts/<name>/home.nix`; it is picked up
automatically. Per-host settings are `me.git.signingKey` and `me.ssh.extraConfig`.

### Installing seamoth from scratch

```bash
just generate seamoth   # writes seamoth.iso to the current directory
```

Write the ISO to a USB stick, boot the laptop from it, run `sudo install-seamoth` and follow the
prompts. After the first boot, clone both repos as in [Setup](#setup), then run `just switch`;
the ISO doesn't contain them, so Home Manager activation fails until they exist.

### Installing a WSL host

```bash
just generate snowfox   # or tadpole; writes <host>.wsl to the current directory (asks for sudo)
```

Copy the file to Windows and install it under the host's name, removing any old copy first:

```powershell
wsl --unregister snowfox   # only when replacing an existing install; this deletes its data
wsl --install --from-file snowfox.wsl --name snowfox
```

The image holds HTTPS clones of this repo and the Neovim config at the built commits (commit and push first), so
switch their `origin` to SSH if you push from there.

### Checks

```bash
just fmt     # format the repo
just check   # check formatting and evaluate every host
```

Git hooks use [lefthook](https://lefthook.dev). Entering the dev shell installs them; outside it,
run `lefthook install` once per clone.

## License

MIT, see [LICENSE](LICENSE).
