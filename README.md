# NixOS-WSL

**NixOS-WSL** 开发环境模板，包含多语言工具链、Herdr Core、Ovis、`nh` 和 Remote-WSL 动态链接兼容层。克隆仓库后可按需调整配置，再应用到自己的 WSL 实例。

## 从源码开始

在 `x86_64` 的 NixOS-WSL 实例中执行以下命令。首次使用 NixOS-WSL 时，先按[上游安装说明](https://nix-community.github.io/NixOS-WSL/install.html)安装基础发行版。若基础系统尚无 Git，可先进入 `nix-shell -p git` 再克隆。

```bash
git clone https://github.com/DotRedstone/nixos-wsl.git ~/nixos-wsl
cd ~/nixos-wsl
# 按需编辑 profiles.nix
sudo nixos-rebuild switch --flake .#wsl \
  --option extra-experimental-features "nix-command flakes"
```

[profiles.nix](./profiles.nix) 中可以调整用户名、主机名、时区、语言和功能开关。已有实例沿用原用户名和主机名。切换后可以用 fish 的 `nrs` 应用更新，用 `nrb` 安排下次启动时应用。需要回退时，可运行 `sudo nixos-rebuild switch --rollback`。

需要清理旧代时，可以运行 `nh clean all --keep 3`。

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

## 使用 SSH

OpenSSH 只监听 TCP `22`。通过 Windows 终端进入 WSL，先把自己的 SSH 公钥加入 `~/.ssh/authorized_keys`，目录权限设为 `700`，文件权限设为 `600`。Windows 本机的 `22` 端口空闲时，可从 Windows 用 `ssh nixos@localhost` 连接。

## 使用 Herdr Core 与 Ovis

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

默认安装 Codex、Pi 和 Skillshare。其他工具可装到 `~/.local/bin`，或在自己的配置中开启 `enableExtraAgentTools` 安装 Claude Code、Cursor CLI、Antigravity CLI 和 Antigravity Tools。旧版自动写入的 `agy` 额度钩子只有在内容仍与旧默认值一致时才会移除。

## 可选：构建 WSL 安装镜像

在已安装 Nix 并启用 Flakes 的 `x86_64-linux` 机器上，从仓库根目录运行：

```bash
nix flake check
nix build .#nixosConfigurations.wsl.config.system.build.tarballBuilder -o result-wsl-builder
sudo -H ./result-wsl-builder/bin/nixos-wsl-tarball-builder ./nixos.wsl
```

分发镜像时使用仓库默认的 `profiles.nix`。使用 WSL 2.4.4 或更新版本时，可以双击 `.wsl` 文件，或在 PowerShell 中导入：

```powershell
wsl --install --from-file .\nixos.wsl --name NixOS
wsl -d NixOS
```

使用 `wsl --import` 时，打包时可将目标文件名改为 `nixos-wsl-installer.tar.gz`。
