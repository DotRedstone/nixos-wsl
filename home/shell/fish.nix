# ---
# Module: Fish Shell
# Description: Interactive fish configuration with vi bindings, plugins, and nh/git abbreviations
# Scope: Home Manager
# ---

{ lib, osConfig, pkgs, ... }:
let
  flake = lib.escapeShellArg osConfig.programs.nh.flake;
in {
  programs.fish = {
    enable = true;

    plugins = [
      { name = "autopair"; src = pkgs.fishPlugins.autopair.src; }
      { name = "done"; src = pkgs.fishPlugins.done.src; }
      { name = "colored-man-pages"; src = pkgs.fishPlugins.colored-man-pages.src; }
    ];

    interactiveShellInit = ''
      set -g fish_greeting
      fish_vi_key_bindings

      set -gx NH_ROM 1

      bind -M insert jk "set fish_bind_mode default; commandline -f backward-char force-repaint"
    '';

    shellAbbrs = {
      # [Git]
      gst = "git status";
      gss = "git status --short";
      ga  = "git add";
      gaa = "git add -A";
      gcm = "git commit -m";
      gd  = "git diff";
      gds = "git diff --staged";
      gsw = "git switch";
      gpl = "git pull --ff-only";
      gps = "git push";
      gl  = "git log --oneline --graph --decorate";

      # [NH & Nix]
      nrs    = "nh os switch -H wsl ${flake}";
      nrb    = "nh os boot -H wsl ${flake}";
      nclean = "nh clean all --keep 3";
      ns     = "nix search nixpkgs";

      # [Zellij]
      zj  = "zellij";
      zn  = "zellij --new-session-with-layout";
      za  = "zellij attach";
      zl  = "zellij list-sessions";
      zk  = "zellij kill-session";

      # [WSL Drives]
      cdd = "cd /mnt/d";
      cdr = "cd /mnt/d/Research";
      cdp = "cd /mnt/d/Projects";
      cds = "cd /mnt/d/Study";
    };
  };
}
