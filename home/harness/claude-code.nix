# ---
# Module: Claude Code CLI
# Description: 可选安装 Claude Code 并保留上游启动入口
# Scope: Home Manager
# ---

{ lib, pkgs, profile, ... }:
let
  claudeCode = pkgs.symlinkJoin {
    name = "claude-code-with-alias";
    paths = [ pkgs.claude-code ];
    # 直接链接上游入口，避免二次包装改变 Ovis 用于识别会话的进程名。
    postBuild = ''
      ln -s claude "$out/bin/claude-code"
    '';
  };
in lib.mkIf (profile.enableExtraAgentTools or false) {
  home.packages = [ claudeCode ];
}
