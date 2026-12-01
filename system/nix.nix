# ---
# Module: Nix & NH Maintenance
# Description: 启用 Flake、nh 和 Nix 存储清理
# Scope: System
# ---

{ profile, ... }: {
  nixpkgs.config.allowUnfree = (profile.enableExtraAgentTools or false) || profile.enableCudaDriver;

  nix = {
    channel.enable = false;
    settings = {
      experimental-features = [ "nix-command" "flakes" ];
      auto-optimise-store = true;
      trusted-users = [ "root" profile.username ];
    };
  };

  # [NH]
  # 统一的系统更新与旧代清理前端
  programs.nh = {
    enable = true;
    flake = "/home/${profile.username}/nixos-wsl";
    clean = {
      enable = true;
      extraArgs = "--keep-since 7d --keep 3";
    };
  };
}
