# Install

On a fresh Mac, in order. Every step is idempotent except the links, which never clobber but can refuse or land inside a directory — see "Traps".

1. The prerequisites, and the clone:

   ```sh
   brew install lefthook gitleaks proto jq bats-core
   git clone https://github.com/LRNZ09/dotconfigs.git ~/Developer/LRNZ09/dotconfigs
   cd ~/Developer/LRNZ09/dotconfigs
   ```

   `bats-core` is what `bin/doctor` runs on; `jq` is what it reads proto's manifests with. Both are in the [brewfile][brewfile] too, so a machine built from that already has them.

2. The clone's own settings. Git carries neither, so each clone needs them once. Run them from the repo root, where step 1 left you:

   - `chmod 700 .` — step 3 links `~/.config/git` and `~/.config/fish` into this directory, and a link is only as private as what it points to. `~/.config` is 700, but git doesn't record directory modes, so a fresh clone is 755 and anyone on the machine could read that config here.
   - `lefthook install` — so gitleaks scans each commit and each push here, not only in CI once the push is public.

3. The six links and the ghostty include. `git` goes last on purpose: from the moment anything displaces `~/.config/git` until the link lands there is no global git config at all, so that window is kept to one command.

   ```sh
   mkdir -p ~/.config ~/.config/ghostty ~/.proto ~/.agents ~/.claude ~/.pi/agent
   ln -s "$PWD/configs/fish" ~/.config/fish
   ln -s "$PWD/configs/proto/.prototools" ~/.proto/.prototools
   ln -s "$PWD/configs/agents/agents.toml" ~/.agents/agents.toml
   ln -s "$PWD/configs/agents/AGENTS.md" ~/.claude/AGENTS.md
   ln -s "$PWD/configs/agents/AGENTS.md" ~/.pi/agent/AGENTS.md
   printf 'config-file = %s\n' "$PWD/configs/ghostty/config.ghostty" \
   	> ~/.config/ghostty/config.ghostty
   ln -s "$PWD/configs/git" ~/.config/git
   ```

   From here the git config runs gitleaks as hooks in every repo, with the configs in `~/.config/gitleaks/`, so every commit and push is refused until both are there. `default.toml` turns on gitleaks' built-in secret rules; `work.toml`, the private work terms, comes from the password manager:

   ```sh
   mkdir -m 700 -p ~/.config/gitleaks
   printf '[extend]\nuseDefault = true\n' > ~/.config/gitleaks/default.toml
   chmod 600 ~/.config/gitleaks/default.toml
   ```

   Then save `work.toml` there from the password manager and `chmod 600` it. `bats bin/gitleaks-hooks.bats` tests the hooks.

   The git config also runs angerona before every push. Until step 5 installs it, git refuses every push.

   `config-local` (the name, email and signing key) and `config-work` (the work identity under `~/Developer/work`) are not in the repo. Copy each `.example` file next to it and fill it in, as [configs/git/README.md](configs/git/README.md) says. Without `config-local`, git refuses every commit, because it has no name or email. Without `config-work`, work repos use the personal identity, and the work-term guard refuses their commits.

4. The toolchains:

   ```sh
   proto install --config-mode global
   ```

5. fisher, and every plugin in `fish_plugins`. A fresh clone has the record and no fisher at all — fisher's own two files are among the ignored ones — so fisher is sourced once from the network and then reads the record. The record's first line is `jorgebucaran/fisher`, so the same command makes fisher itself permanent:

   ```fish
   curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish | source
   fisher update
   grep -qx /opt/homebrew/bin/fish /etc/shells || echo /opt/homebrew/bin/fish | sudo tee -a /etc/shells
   chsh -s /opt/homebrew/bin/fish
   cargo install --locked --git https://github.com/beautifoo/angerona
   ```

   The two lines after `fisher update` make Homebrew's fish the login shell. `chsh` refuses a shell that `/etc/shells` does not list, and the `grep` keeps a rerun from adding it twice. The last line installs angerona, the push guard from step 3. `angerona doctor` checks its hook.

   `fisher update` with no arguments is the command that reads `fish_plugins`: it installs what the file lists and this machine lacks, removes what it no longer lists, and moves the rest to the newest release its pin allows. It is also how a machine catches up after a pull changes the record.

   To add a plugin, append it to `fish_plugins`, run `fisher update`, and commit the file. `fisher install <plugin>` would also work, but it rewrites `fish_plugins` from fisher's list of what is installed. Any declared plugin fisher knows under another name loses its pin — `jhillyerd/plugin-git@v0.4` had been installed unpinned, so an install would have committed it as bare `jhillyerd/plugin-git`.

6. The skills. `npx` is only on `PATH` via step 5's fish, which proto's `conf.d/proto.fish` activates — zsh never gets it from `proto install` alone. Run this in that same fish shell, and after the link: run first, dotagents writes its own default `agents.toml` there.

   ```fish
   npx @sentry/dotagents --user install
   ```

7. The macOS settings. Quit Safari, Mail, Calendar and Music first, because they overwrite their settings when they quit. Run it in fish: two of its lines use fish quoting.

   ```fish
   fish configs/macos/defaults.fish
   ```

   Its last lines restart the Dock, Finder and the menu bar. Then log out and back in once, because the keyboard, quote and language settings take effect only after a new login. Safari and Mail keep their settings in sandboxed folders, so the terminal needs Full Disk Access (System Settings > Privacy & Security), or their lines fail with "Could not write domain". `bin/doctor` does not check these settings.

8. Verify:

   ```sh
   ./bin/doctor
   ```

   It exits 0 when this machine matches the record, and names whatever does not — so a run of this list that stopped halfway is finished by reading its output. Each assertion, and the reason it exists, is one named test in `bin/doctor.bats`.

## Traps

- `--config-mode global` is not optional. A bare `proto install` defaults to `upwards` mode, never loads the global record at all, and reports "nothing to install" while exiting 0.
- fish creates `~/.config/fish` on its first run, so on a machine that has started fish once, there is a directory at the path, and `ln -s` quietly puts the link inside it rather than refusing. Move it aside rather than deleting it first: `mv ~/.config/fish ~/config-fish.bak`. The old directory may hold `fish_variables`, which is every `set -U` value this machine had.
- On a machine where dotagents already ran, `~/.agents/agents.toml` is a regular file and `ln -s` refuses too. Move it aside the same way: `mv ~/.agents/agents.toml ~/agents.toml.bak`.
- `~/.config/git` and `~/.config/fish` are links **into this repo**, so `rm -rf ~/.config/fish/` — with the trailing slash — follows the link and empties `configs/fish/` here. See "The hazard of a linked directory" in the [README](README.md).
- There used to be a 714-line `bin/install` doing all of the above. It was built for a provisioner that no longer exists; step 3 less its agents link, plus step 2, is what it did.

[brewfile]: https://github.com/LRNZ09/brewfile
