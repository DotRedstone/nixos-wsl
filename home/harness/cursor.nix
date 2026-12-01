# ---
# Module: Cursor CLI
# Description: Cursor terminal coding agent CLI (cursor-agent)
# Scope: Home Manager
# ---

{ lib, pkgs, profile, ... }: lib.mkIf (profile.enableExtraAgentTools or false) {
  home.packages = [
    pkgs.cursor-cli
  ];
}
