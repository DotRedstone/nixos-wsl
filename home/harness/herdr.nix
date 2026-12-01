# ---
# Module: Herdr Core Runtime
# Description: 提供持久终端后端与 hc 命令
# Scope: Home Manager
# ---

{ pkgs, ... }: {
  home.packages = [ pkgs.herdr-core ];
}
