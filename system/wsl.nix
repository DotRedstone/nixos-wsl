# ---
# Module: WSL Baseline
# Description: Core NixOS-WSL settings, default user, and optional runtime switches
# Scope: System
# ---

{ lib, pkgs, profile, ... }: {
  networking.hostName = profile.hostName;

  wsl = {
    enable = true;
    defaultUser = profile.username;
    startMenuLaunchers = true;

    # 允许在 WSL 内直接调用 Windows 侧 .exe
    interop.register = true;

    wslConf = {
      automount.enabled = true;
      network.generateResolvConf = true;
    };

    # 需在 WSL 内使用宿主机 NVIDIA GPU 时在 profiles.nix 开启
    useWindowsDriver = profile.enableCudaDriver;
  };

  users.users.${profile.username} = {
    isNormalUser = true;
    shell = pkgs.fish;
    extraGroups = [ "wheel" ] ++ lib.optionals profile.enableDocker [ "docker" ];
  };

  programs.fish.enable = true;
  security.sudo.wheelNeedsPassword = false;

  virtualisation.docker.enable = profile.enableDocker;

  # [Network MTU]
  # 防止 WSL2 mirrored 镜像的 Windows TUN 网卡超大 MTU（如 9000）导致 TLS 大包黑洞
  boot.kernel.sysctl."net.ipv4.tcp_mtu_probing" = 1;

  systemd.services.wsl-clamp-jumbo-mtu = {
    description = "Clamp jumbo MTU (>1500) on WSL mirrored interfaces";
    wantedBy = [ "multi-user.target" ];
    after = [ "network.target" ];
    path = [ pkgs.iproute2 ];
    serviceConfig = {
      Type = "simple";
      Restart = "always";
      RestartSec = 2;
    };
    script = ''
      clamp_all() {
        for mtu_file in /sys/class/net/eth*/mtu; do
          [ -r "$mtu_file" ] || continue
          ifname="''${mtu_file#/sys/class/net/}"
          ifname="''${ifname%/mtu}"
          mtu="$(cat "$mtu_file" 2>/dev/null || echo 0)"
          if [ "$mtu" -gt 1500 ] 2>/dev/null; then
            ip link set dev "$ifname" mtu 1400 || true
          fi
        done
      }

      clamp_all
      ip monitor link | while read -r line; do
        case "$line" in
          *"mtu "*) clamp_all ;;
        esac
      done
    '';
  };

  # 减小镜像体积，保留基础网络与核心命令行工具
  documentation.nixos.enable = false;

  environment.systemPackages = with pkgs; [
    git
    curl
    wget
    vim
  ];

  system.stateVersion = "24.11";
}
