# zshine

A fast, good-looking zsh that works right after install, on macOS and Linux. [中文说明](README.zh-CN.md)

![Tips card and some of the themes](assets/preview.png)

## Install

```sh
curl -fsSL https://raw.githubusercontent.com/Weihong-Liu/zshine/main/install.sh | sh
```

Then open a new terminal. To read the script first, clone the repo and run `sh install.sh`.

- macOS and Linux, x86_64 and arm64. Root is only needed if zsh, git, curl or tar are missing.
- Your `.zshrc` is backed up, and one marked block is added to it. Plugins you already load (for example through oh-my-zsh) are not loaded twice.
- Tools you already have are used as they are. The rest go into `~/.local/share/zshine`, at pinned versions checked against SHA-256. Plugins and theme collections are pinned to commits.

Options: `--minimal` (Starship themes only), `--yes` (no questions), `--no-zshrc`.
With a pipe: `curl -fsSL … | sh -s -- --minimal`

## What you get

| Key or command | What it does |
|---|---|
| `Ctrl-R` | Search history ([Atuin](https://github.com/atuinsh/atuin), local only). Enter puts the command on the prompt without running it |
| some text, then `↑` | Only history containing that text |
| `→` | Accept the grey suggestion |
| `z words` / `zi` | Jump to a visited directory / pick one from a list ([zoxide](https://github.com/ajeetdsouza/zoxide)) |
| `Ctrl-T` | Find a file and insert its path ([fzf](https://github.com/junegunn/fzf)) |
| `Tab` | Completion menu with previews ([fzf-tab](https://github.com/Aloxaf/fzf-tab)) |
| `ll` / `la` / `lt` | Details / hidden files / tree ([eza](https://github.com/eza-community/eza)) |
| `prompt-theme` | Theme picker |
| `tips` | The tips card, which adapts to the width of the terminal. `tips off` stops it from showing in new terminals |

If you use nvm, remove its lines from `.zshrc`: zshine puts your default node on `PATH` and loads nvm the first time you call it.

## Themes

Run `prompt-theme`. Arrow keys preview, Enter applies, Esc cancels, typing searches. There are nearly 300:

- `starship/…`: 19 made for zshine, plus the official [Starship](https://starship.rs) presets
- `posh/…`: the [Oh My Posh](https://ohmyposh.dev) collection
- `omz/…`: the [oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) themes

`prompt-theme tokyo-tags` switches directly. Your own Starship configs in `~/.config/zshine/themes/*.toml` show up in the list.

Most themes need a [Nerd Font](https://www.nerdfonts.com) set in your terminal. Without one, icons show as boxes; the default theme `plain` works with any font. If Powerlevel10k is active, zshine leaves the prompt alone.

## Configure

`~/.config/zshine/config.zsh` is read first. To turn parts off:

```zsh
ZSHINE_DISABLE=(atuin aliases tips)
# also: fzf zoxide nvm prompt fzf-tab zsh-autopair fast-syntax-highlighting
#       zsh-history-substring-search zsh-autosuggestions
```

For your own tips, put lines of `key|description|#color|example` in `~/.config/zshine/tips.txt` (color and example are optional).

If GitHub is slow for you, set `ZSHINE_GITHUB` to a mirror when installing. Tool downloads are still checked against the pinned SHA-256.

## Update, check, uninstall

```sh
zshine update
zshine doctor
zshine uninstall          # --purge also removes settings
```

zshine looks for a new version once a week, in the background, and asks when there is one. Nothing is sent except a normal `git` request to the repository. To change this, in `config.zsh`:

```sh
ZSHINE_UPDATE=ask       # ask (default), remind: only tell me, auto: update without asking, off
ZSHINE_UPDATE_DAYS=7
```

Uninstalling removes the block from `.zshrc` and keeps your history.

## Known limits

- There is no prebuilt eza for macOS. It is installed with Homebrew if you have it; otherwise `ll` and `la` use `ls`, and `lt` is not available. The same applies on Alpine arm64.
- After switching to an Oh My Posh or oh-my-zsh theme, other open terminals need `exec zsh`.
- On Ubuntu, if zsh asks about "insecure directories" at startup, the question comes from `/etc/zsh/zshrc`. Put `skip_global_compinit=1` in `~/.zshenv`; zshine sets up completion itself. This also makes startup faster.

## Development

`sh tests/clean-env.sh` installs, tests and uninstalls in the current `$HOME`, **overwriting its `.zshrc`**, so run it in a container. `scripts/update-lock.py` refreshes the pinned versions.

MIT licensed. The tools, plugins and theme collections are downloaded from their own projects and keep their own licenses.
