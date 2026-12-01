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
│   ├── nix.nix        # Flakes、nh 与 Nix 存储清理
│   ├── nix-ld.nix     # programs.nix-ld + 动态运行库（VS Code/Cursor Remote-WSL）
│   ├── fonts.nix      # 开源字体栈（Maple Mono NF CN / Inter / Noto CJK）与 fontconfig
│   ├── keyring.nix    # GNOME Keyring 与 libsecret
│   ├── sshd.nix       # OpenSSH，端口 22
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
nix build .#nixosConfigurations.wsl.config.system.build.tarballBuilder -o result-wsl-builder
sudo -H ./result-wsl-builder/bin/nixos-wsl-tarball-builder ./nixos.wsl
```

镜像使用 `profiles.nix` 中的设置。分发给他人时使用仓库默认值。默认用户为 `nixos`，时区为 UTC，Git 身份由使用者在自己的工作区配置。需要传统导入时，可以把输出文件名改成 `nixos-wsl-installer.tar.gz`。

## Windows 端导入与日常使用

### 1. 导入镜像（PowerShell）

```powershell
# WSL 2.4.4 或更新版本可以双击 .wsl，或用 PowerShell 导入：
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

已有实例升级时，沿用其用户名和主机名。时区和语言可分别通过 `timeZone`、`locale` 设置。首次切换使用上面的显式路径，之后可以用 fish 的 `nrs` 和 `nrb`。切换失败时，可使用 `sudo nixos-rebuild switch --rollback` 恢复上一代系统。

### 3. 使用 SSH

OpenSSH 只监听 TCP `22`。通过 Windows 终端进入 WSL，先把自己的 SSH 公钥加入 `~/.ssh/authorized_keys`，目录权限设为 `700`，文件权限设为 `600`。Windows 本机的 `22` 端口空闲时，可从 Windows 用 `ssh nixos@localhost` 连接。

### 4. 使用 Herdr Core 与 Ovis

进入 WSL 用户会话后，systemd 先启动 Herdr Core，再启动 Ovis。Windows 浏览器通过 WSL 的 localhost 转发打开 `http://localhost:7317`。从 `hc` 创建的终端可在 Ovis 中继续操作。重启 Ovis 时终端仍由 Herdr Core 持有。关闭整个 WSL 实例会结束其中的进程。

```bash
hc --version
systemctl --user status herdr-core.service ovis.service
ovis status

# 使用自己的账号完成 Codex 登录后，在项目目录启动会话
hc run --bg --name codex --cwd "$PWD" codex --no-daemon
hc ls
```

Ovis 默认只在回环地址监听。`7317` 已被占用时，先用 `ovis status` 确认地址。如果 Windows 端占用了同一个端口，可在 `~/.config/ovis/env` 中设置 `PORT=17317`，运行 `systemctl --user restart ovis.service` 后重新打开。配对、账号和凭据由使用者自行管理。可将 `enableOvis` 设为 `false` 停用网页服务。

镜像预装 Codex、Pi 和 Skillshare。其他工具可装到 `~/.local/bin`，或在自己的配置中开启 `enableExtraAgentTools` 安装 Claude Code、Cursor CLI、Antigravity CLI 和 Antigravity Tools。旧版自动写入的 `agy` 额度钩子只有在内容仍与旧默认值一致时才会移除。
