# NixOS-WSL

可独立构建和分发的 **NixOS-WSL** 开发环境模板，包含多语言工具链、Herdr Core、Ovis、`nh` 和 Remote-WSL 动态链接兼容层。

## 目录结构

```text
.
├── flake.nix          # Flake 入口（nixpkgs + nixos-wsl + home-manager）
├── profiles.nix       # 用户身份与可选功能
├── pkgs/herdr-core/   # Herdr Core 源码构建
├── system/
│   ├── default.nix    # 系统总开关
│   ├── wsl.nix        # NixOS-WSL 基线、默认用户、interop 与可选 Docker/GPU
│   ├── nix.nix        # Flakes、国内镜像源、nh（NH_FLAKE + 自动清理）与 GC
│   ├── nix-ld.nix     # programs.nix-ld + 动态运行库（VS Code/Cursor Remote-WSL）
│   ├── fonts.nix      # 开源字体栈（Maple Mono NF CN / Inter / Noto CJK）与 fontconfig
│   ├── keyring.nix    # GNOME Keyring 与 libsecret
│   ├── sshd.nix       # OpenSSH 服务（监听 22 与 520 端口）
│   └── locale.nix     # UTF-8 Locale 与时区
└── home/
    ├── default.nix    # 用户总开关
    ├── shell/         # fish、starship、zellij、direnv
    ├── cli/           # core、modern、network、git
    ├── dev/           # python、node、go、rust、cpp、java
    ├── harness/       # Herdr Core、Ovis、Skillshare 与 Agent CLI
    └── editor/        # 轻量 neovim
```

## 在 Linux 主机上打包分发镜像

在已安装 Nix（启用 Flakes）的 `x86_64-linux` 机器上拉取仓库、按需修改 [profiles.nix](./profiles.nix) 后即可直接构建：

```bash
git clone https://github.com/DotRedstone/nixos-wsl.git
cd nixos-wsl

# 可选：按需调整 profiles.nix 中的身份与功能开关
$EDITOR profiles.nix

# 校验配置
nix flake check

# 生成可直接供 Windows 导入的 .wsl 镜像（输出在当前目录）
nix run .#nixosConfigurations.wsl.config.system.build.tarballBuilder -- --wsl
```

如果只需要 `.tar.gz` 压缩包，去掉 `-- --wsl` 即可。

## Windows 端导入与日常使用

### 1. 导入镜像（PowerShell）

```powershell
# Windows 11 (WSL 2.4+) 推荐直接导入 .wsl：
wsl --install --from-file .\nixos.wsl --name NixOS

# 传统方式导入 .tar.gz：
# wsl --import NixOS C:\WSL\NixOS .\nixos-wsl-installer.tar.gz
```

进入系统：

```powershell
wsl -d NixOS
```

### 2. 日常更新与维护（WSL 内）

在 WSL 内将本仓库单独克隆到 `~/nixos-wsl`，按需修改 [profiles.nix](./profiles.nix)，再应用配置：

```bash
git clone https://github.com/DotRedstone/nixos-wsl.git ~/nixos-wsl
# 按需编辑 ~/nixos-wsl/profiles.nix
# 使用 nh 应用系统与 Home Manager 配置
nh os switch -H wsl ~/nixos-wsl

# 清理旧一代与 Nix store
nh clean all --keep 3
```

首次从原 dotfiles WSL 配置迁移时，沿用原实例的用户名、主机名和时区。需要保留原中文环境时，将 `locale` 设为 `zh_CN.UTF-8`。首次切换使用上面的显式路径，之后 fish 的 `nrs` 和 `nrb` 会指向独立仓库。切换失败时，可使用 `sudo nixos-rebuild switch --rollback` 恢复上一代系统。

### 3. 使用 Herdr Core 与 Ovis

Herdr Core 提供 `hc` 命令。Ovis 通过 systemd 用户服务启动，在 WSL 中默认监听 `127.0.0.1:7317`。系统启动并进入用户会话后，可在 Windows 浏览器打开 `http://localhost:7317`，前提是 WSL 的 localhost 转发可用。可将 `profiles.nix` 中的 `enableOvis` 设为 `false` 以停用 Ovis。

```bash
hc --version
systemctl --user status ovis.service
curl -fsS http://127.0.0.1:7317/api/health

claude         # Claude Code
codex          # OpenAI Codex CLI
cursor-agent   # Cursor CLI
pi             # Pi Coding Agent
agy            # Antigravity CLI
skillshare     # 跨 CLI 同步 skills / agents / MCP
```

从旧版升级时，旧 `herdr` 命令和 `hd`、`hdl`、`hda` 缩写会从受管环境移除。Windows 侧此前同步的 Herdr 插件与布局仍保存在原目录，可在确认不再使用后手动清理。Skillshare 由用户按需初始化和运行，Claude Code 的设置由用户或 CLI 管理；已有设置文件保留。旧版自动写入的 `agy` 额度钩子只有在内容仍与旧默认值一致时才会移除。
