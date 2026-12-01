# ---
# Module: SSH Daemon
# Description: 通过标准端口提供 SSH 公钥登录
# Scope: System
# ---

{ ... }: {
  services.openssh = {
    enable = true;
    ports = [ 22 ];
    openFirewall = true;
    settings = {
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
