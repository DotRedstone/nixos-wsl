# ---
# Module: Git Configuration
# Description: Parameterized Git identity and sensible workflow defaults
# Scope: Home Manager
# ---

{ lib, profile, ... }:
let
  identity = lib.optionalAttrs (profile.gitName != null) { name = profile.gitName; }
    // lib.optionalAttrs (profile.gitEmail != null) { email = profile.gitEmail; };
in {
  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "main";
      pull.rebase = false;
      push.autoSetupRemote = true;
      core.autocrlf = "input";
    } // lib.optionalAttrs (identity != { }) { user = identity; };
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };
}
