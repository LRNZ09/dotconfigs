# git

My global Git configuration. Through `~/.config/git` — a symlink into this repo's `configs/git`, made by step 3 of [INSTALL.md](../../INSTALL.md) — Git reads `config` here as its global config file and `ignore` as its global excludes file. Neither needs an `[include]` line or a `core.excludesfile` setting: both are Git's own default paths, and the link is what makes them resolve here.

Because this *is* the global config, anything that writes to it — `git config --global`, `gh auth setup-git`, `git-credential-manager configure` — shows up as a worktree modification of `configs/git/config`. A machine that has drifted from the record says so in `git status`.

## Per-machine identity

Signing keys and identities differ per machine, so they live in untracked files next to this one, loaded via `include` rules in `config`. Git silently skips a missing include, so each machine only sets what it needs.

- **Name, email and signing key** — copy `config-local.example` to `config-local` and fill it in. Git loads it in every repo. `config` itself holds no name or email. Some tools read `git config --global --get user.email`, which does not read include files. They copy the result into `GIT_AUTHOR_*` and `GIT_COMMITTER_*`, and these variables override the name and email from every `includeIf`. Because `config` holds no email, such tools find none.
- **Work/per-directory identity** — copy `config-work.example` to `config-work` and fill in your details. The `[includeIf "gitdir:…"]` rule in `config` loads it after `config-local`, so it overrides `config-local` inside work directories. A tool that keeps work repos in another folder needs its own rule at the end of `config-local`. `config-local.example` shows how.

For an `includeIf` rule to match, its folder (such as `~/Developer/work`) must be a real directory all the way down, and the repos must physically live inside it. A symlink anywhere in the *pattern* path, or a repo whose real location is outside it, never matches and says nothing — and the failure mode is signing work commits with the personal key.

Secret scanning, the fish and ghostty configuration, and why any of this is a symlink: see the [repo README](../../README.md).
