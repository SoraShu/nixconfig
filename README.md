# Nix 配置

一个用户、多台主机；Home Manager 独立于 nix-darwin 更新，共用 `flake.lock`。

## 主机清单

在 `config.toml` 中维护用户名及 `[[hosts]]`：

| 字段 | 含义 |
| --- | --- |
| `hostname` | 唯一的短主机名，对应 `hostname -s` |
| `system` | `aarch64-darwin`、`x86_64-darwin`、`aarch64-linux` 或 `x86_64-linux` |
| `deployment` | `darwin` 同时提供系统和 Home Manager 配置；`home` 仅提供 Home Manager |
| `is_server` | 可选，默认 `false`；服务器不安装输入法词库 |

当前 `tashkent` 管理 macOS 系统和个人环境，`minsk` 只管理 Linux 用户环境。
`home` 可用于普通 Linux、NixOS 或仅使用 Home Manager 的 Mac；不根据 Linux 平台推断它是 NixOS。
完整的 NixOS 系统管理需要在有实际机器时补充 `nixosConfigurations` 和相应硬件配置。

配置不保存仓库的绝对路径。可以把仓库放在任意位置，`just` 会使用其所在目录。
`just config` 只显示清单，不会覆盖文件。

## 常用命令

需要支持 flakes 的 Nix，以及 `just`、`nh`。新机器可以先通过
`nix shell nixpkgs#just nixpkgs#nh` 临时取得命令，再进入仓库操作。
Mac 还需要手动安装 Homebrew；安装 MAS 应用前需登录 App Store。

Mac 激活时会用 Homebrew Bundle 的 `zap` 清理清单外的 cask 及其关联文件。
Bundle 也会核对 formula、tap 和 App Store 应用。手动安装后希望保留的软件，应先登记到 `darwin/apps.nix`。

```sh
just                       # 查看入口
just config                # 查看主机清单
just fmt                   # 格式化 Nix 文件
just check                 # 格式、脚本语法及所有已声明主机的求值检查
just build                 # 构建当前主机，不应用
just switch                # 构建成功后应用当前主机配置

just home-switch           # 只更新用户环境
just darwin-switch         # 只更新 macOS 系统
just home-switch --backup-extension backup

just host=minsk home-build # 指定目标；构建需要匹配的平台或远程 builder
just check-build           # 完整构建当前平台的 checks，不应用

just version-bump          # 更新全部 flake inputs，成功后检查所有主机
just switch                # 将通过检查的配置构建并应用到当前主机
```

默认使用 `hostname -s` 选择主机，使用 TOML 中的用户名选择 Home 配置。
`home-build`、`home-switch`、`darwin-build`、`darwin-switch` 支持额外的 `nh` 参数，并保留参数中的空格。
日常构建与切换使用已有 lock。运行 `just version-bump` 会依次执行 `just update` 和 `just check`。
若只升级某个输入，例如 nixpkgs，可运行 `just update nixpkgs`，再运行 `just check`。

`just switch` 先构建 Home Manager 和该主机的 Darwin 配置；任何构建失败都会停止。
全部构建成功后，先应用 Darwin，再应用 Home Manager。`home` 主机只处理 Home Manager。
这是两次独立激活；如果激活阶段失败，之前成功的激活不会自动回滚。
系统与 Home Manager 的 generations 仍分别管理。

也可以在仓库中直接使用 `nh home switch . --configuration sorashu@tashkent`。
不设置全局 `NH_FLAKE`，避免移动仓库后留下失效路径。

Git flake 只包含 Git 已跟踪的文件。新增模块后，先将新文件加入 Git 索引，再使用默认入口。
暂存前可以用 `just flake="path:$PWD" check` 检查整个工作目录；此方式会包含未跟踪文件，适合本地验证。

## 模块划分

- `home/default.nix`：显式选择共享模块、平台模块及可选词库。
- `home/common.nix`：共享的个人环境和程序模块；Git、Neovim、SSH 客户端在仅使用 HM 的主机上也可用。
- `home/darwin.nix`：Homebrew 路径、`iproute2mac`、存在 OrbStack 时启用的补全。
- `home/linux.nix`：Linux 家目录和 `iproute2`。
- `home/yazi.nix` 从固定版本的 Catppuccin/Yazi 获取 Macchiato Blue 界面主题。预览语法高亮与 Bat 共用 `home/themes/catppuccin-bat.nix`。
- `darwin/`：系统账户、登录 shell、Nix daemon、系统设置和 macOS 应用。

共享程序模块主要配置个人使用习惯；服务、登录环境和系统维护工具留在系统层。
当前两台主机共享开发工具列表，`is_server` 不会自动删除开发环境。
对版本敏感的项目依赖应放在项目自己的 devShell 中。

Darwin 在 `darwin/nix-core.nix` 中配置二进制缓存及公钥。优先级数值越小越优先，
依次为 USTC 镜像（10）、nix-community（30）、Nix 官方缓存（40）。
仅使用 Home Manager 的主机沿用该机器自身的 Nix 缓存设置。
系统 GC 与用户 profile 清理保留原有设置，分别由 nix-darwin 和 Home Manager 中的 nh 管理。

保留原有 `stateVersion` 和 Yazi 的 `yy` 命令；更新依赖时不自动修改它们。

## 检查范围

`checks.<system>.home-<hostname>` 指向实际的 Home Manager activation package，
`checks.<system>.darwin-<hostname>` 指向 Darwin 系统构建目标。
`just check` 检查 Nix 格式、管理脚本语法和所有构建目标的求值，能发现不支持的平台包和模块求值错误。

求值通过不代表软件已成功构建，也不验证服务运行状态。
`just build` 或 `just check-build` 用于本平台完整构建；跨平台构建需要对应执行环境或 builder。

增加主机时，添加一条 TOML 记录即可复用当前模块。
需要主机专属设置时，再从该主机的入口显式引入模块；不递归加载目录中的所有 `.nix` 文件。
