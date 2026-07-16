# devenv — dotfiles

XDG-native configuration for Emacs and Zsh. The git repo lives here at
`~/.config/.git` (no `~/.git` at the home root), and the real config files live
in folders that Emacs and Zsh find natively — no symlinks.

## Layout

```
~/.config/
├── emacs/
│   └── init.el      # Emacs config (Emacs 27+ uses ~/.config/emacs/ automatically)
└── zsh/
    └── .zshrc       # sourced because ~/.zshenv sets ZDOTDIR to here
```

## Bootstrapping a new machine

1. Clone into `~/.config`:
   ```sh
   git clone https://github.com/Roxxi/devenv.git ~/.config   # or add as a remote to an existing ~/.config
   ```
2. Create the one file that must live at the home root — it points zsh here:
   ```sh
   echo 'export ZDOTDIR="$HOME/.config/zsh"' > ~/.zshenv
   ```
3. Make sure there is **no** `~/.emacs` file and **no** `~/.emacs.d/` directory
   (either will override `~/.config/emacs/`).
4. Launch Emacs once; it installs its packages from MELPA on first run.

## Pushing this repo & the master -> main cutover

This repo was recreated with a fresh history, so the first push replaces the old
`devenv` layout and needs `--force`:

```sh
git -C ~/.config push -u --force origin main
```

Then make `main` the default branch on GitHub and retire `master` (GitHub won't
let you delete `master` while it's still the default, so order matters):

```sh
gh repo edit Roxxi/devenv --default-branch main   # or: Settings > General > Default branch
git push origin --delete master                   # only after the default is main
git -C ~/.config remote set-head origin main      # point origin/HEAD at main
```

## Notes

- `~/.zshenv` is intentionally *not* in this repo: zsh hard-codes reading
  `$HOME/.zshenv`, and it can't be relocated into `~/.config`. It's a single
  line (step 2 above) — that's the only thing that lives outside this repo.
