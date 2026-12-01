# NixOS-WSL Agent 协作指南

先运行 `git status --short`，再阅读 [README.md](./README.md)。本仓库提供独立的 `nixosConfigurations.wsl`，系统模块放在 `system/`，用户模块放在 `home/`，身份与功能开关放在 `profiles.nix`。保留模板的虚构身份和通用配置；主机专属端点、凭据和服务状态留在部署环境。

```bash
nix flake check --no-build --no-update-lock-file
nix eval --raw .#nixosConfigurations.wsl.config.system.build.tarballBuilder.drvPath
```

上述命令验证 Nix 求值。改动软件包时验证对应构建；改动激活脚本、systemd 用户服务或 Windows 互操作时，在 WSL 内单独核验。系统切换命令见 README。
