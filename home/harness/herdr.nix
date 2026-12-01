# ---
# Module: Herdr Core Runtime
# Description: 提供持久终端后端与 hc 命令
# Scope: Home Manager
# ---

{ config, lib, pkgs, ... }:
let
  path = lib.concatStringsSep ":" [
    "${config.home.homeDirectory}/.local/bin"
    "${config.home.profileDirectory}/bin"
    "/run/current-system/sw/bin"
  ];
in {
  home.packages = [ pkgs.herdr-core ];
  home.sessionPath = [ "${config.home.homeDirectory}/.local/bin" ];

  # 由 Ovis 启动此单元，持久终端的进程组独立于网页服务。
  systemd.user.services.herdr-core = {
    Unit.Description = "Herdr Core terminal server";
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${lib.getExe pkgs.herdr-core} server start";
      Environment = [ "PATH=${path}" "SHELL=${lib.getExe pkgs.fish}" ];
    };
  };
}
