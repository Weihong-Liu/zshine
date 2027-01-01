# zshine

装好就能用的 zsh：快、好看，支持 macOS 和 Linux。[English](README.md)

![技巧卡片和部分主题](assets/preview.png)

## 安装

```sh
curl -fsSL https://raw.githubusercontent.com/Weihong-Liu/zshine/main/install.sh | sh
```

装完打开一个新终端。想先看脚本内容，可以克隆仓库后运行 `sh install.sh`。

- 支持 macOS 和 Linux，x86_64 和 arm64。只有缺少 zsh、git、curl 或 tar 时才需要 root。
- 会先备份 `.zshrc`，再加入一段带标记的配置。你已经加载的插件（比如通过 oh-my-zsh）不会重复加载。
- 系统里已有的工具直接使用，缺的装到 `~/.local/share/zshine`，版本固定并校验 SHA-256；插件和主题库固定到具体提交。

选项：`--minimal`（只装 Starship 主题）、`--yes`（不提问）、`--no-zshrc`（不改 `.zshrc`）。
通过管道安装时这样写：`curl -fsSL … | sh -s -- --minimal`

## 功能

| 按键或命令 | 作用 |
|---|---|
| `Ctrl-R` | 搜索历史（[Atuin](https://github.com/atuinsh/atuin)，只存本机），回车后放进命令行，不直接执行 |
| 输入几个字再按 `↑` | 只翻包含这些字的历史 |
| `→` | 补全灰色提示 |
| `z 关键词` / `zi` | 跳到去过的目录 / 从列表里选（[zoxide](https://github.com/ajeetdsouza/zoxide)） |
| `Ctrl-T` | 查找文件并填入路径（[fzf](https://github.com/junegunn/fzf)） |
| `Tab` | 带预览的补全列表（[fzf-tab](https://github.com/Aloxaf/fzf-tab)） |
| `ll` / `la` / `lt` | 详细 / 含隐藏文件 / 树状（[eza](https://github.com/eza-community/eza)） |
| `prompt-theme` | 主题选择器 |
| `tips` | 技巧卡片，按窗格宽度自动调整，`tips off` 关闭自动显示 |

如果你用 nvm，可以删掉 `.zshrc` 里加载它的那几行：zshine 会直接把默认版本的 node 放进 `PATH`，首次运行 `nvm` 时才加载 nvm。

## 主题

运行 `prompt-theme`：方向键预览，回车切换，Esc 取消，打字搜索。一共近 300 套：

- `starship/…`：为 zshine 制作的 19 套，加上 [Starship](https://starship.rs) 官方预设
- `posh/…`：[Oh My Posh](https://ohmyposh.dev) 主题库
- `omz/…`：[oh-my-zsh](https://github.com/ohmyzsh/ohmyzsh) 主题

`prompt-theme tokyo-tags` 可以直接切换。把自己的 Starship 配置放进 `~/.config/zshine/themes/`（`.toml` 文件），就会出现在列表里。

大部分主题需要在终端里设置 [Nerd Font](https://www.nerdfonts.com) 字体，否则图标会显示成方框；默认主题 `plain` 用任何字体都行。如果正在使用 Powerlevel10k，zshine 不会改动提示符。

## 配置

`~/.config/zshine/config.zsh` 会最先加载。关闭部分功能：

```zsh
ZSHINE_DISABLE=(atuin aliases tips)
# 还可以写：fzf zoxide nvm prompt fzf-tab zsh-autopair fast-syntax-highlighting
#           zsh-history-substring-search zsh-autosuggestions
```

自定义技巧卡片：在 `~/.config/zshine/tips.txt` 里每行写一条 `按键|说明|#颜色|例子`（颜色和例子可以不写）。

访问 GitHub 较慢时，安装前把 `ZSHINE_GITHUB` 设为镜像地址。工具下载后仍会校验固定的 SHA-256。

## 更新、检查、卸载

```sh
zshine update
zshine doctor
zshine uninstall          # 加 --purge 会同时删除设置
```

zshine 每周在后台检查一次新版本，有更新时会在打开终端时询问。除了向仓库发一次普通的 `git` 请求，不会发送任何信息。可以在 `config.zsh` 里修改：

```sh
ZSHINE_UPDATE=ask       # ask 询问（默认）、remind 只提醒、auto 直接更新、off 关闭
ZSHINE_UPDATE_DAYS=7
```

卸载会移除 `.zshrc` 里的那段配置，保留你的命令历史。

## 已知限制

- eza 没有官方的 macOS 安装包。有 Homebrew 时会用它安装，否则 `ll`、`la` 使用 `ls`，`lt` 不可用。Alpine arm64 也一样。
- 换成 Oh My Posh 或 oh-my-zsh 主题后，其他已打开的终端要运行 `exec zsh`。
- 在 Ubuntu 上，如果启动时 zsh 询问 “insecure directories”，这个提示来自 `/etc/zsh/zshrc`。在 `~/.zshenv` 里加一行 `skip_global_compinit=1` 即可，补全由 zshine 自己初始化，启动也会更快。

## 开发

`sh tests/clean-env.sh` 会在当前 `$HOME` 里安装、测试再卸载，并**覆盖其中的 `.zshrc`**，请在容器里运行。`scripts/update-lock.py` 用来更新固定的版本。

使用 MIT 许可证。工具、插件和主题库都从各自的项目下载，遵循它们自己的许可证。
