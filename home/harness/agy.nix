# ---
# Module: Antigravity CLI
# Description: Official Antigravity terminal CLI (agy)
# Scope: Home Manager
# ---

{ lib, pkgs, profile, ... }:
let
  agyCli = pkgs.stdenv.mkDerivation {
    pname = "antigravity-cli";
    version = "1.5.17";

    src = pkgs.fetchurl {
      url = "https://storage.googleapis.com/antigravity-public/antigravity-cli/1.5.17-4823843970351104/linux-x64/cli_linux_x64.tar.gz";
      hash = "sha512-calnqhbgq12HGWvNZ3ITC9q1Wy/XaM0k0hsdpAH/n2AoC5dsrT3BSi1kYjOw6vjK+HxJDu1zBE1UVQy7PY1n0g==";
    };

    nativeBuildInputs = [ pkgs.autoPatchelfHook ];

    dontUnpack = true;

    installPhase = ''
      runHook preInstall
      mkdir -p work "$out/bin"
      tar -xzf "$src" -C work
      bin=$(find work -maxdepth 2 -type f | head -n 1)
      install -m755 "$bin" "$out/bin/agy"
      runHook postInstall
    '';

    meta = with pkgs.lib; {
      description = "Google Antigravity terminal CLI";
      homepage = "https://antigravity.google";
      platforms = [ "x86_64-linux" ];
      mainProgram = "agy";
    };
  };
in {
  home.packages = lib.optional (profile.enableExtraAgentTools or false) agyCli;

  # 旧模块曾把 Herdr 的 statusLine 写入用户设置。只移除原样保留的旧默认值。
  home.activation.removeLegacyAgyStatusLine = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    (
      target="$HOME/.gemini/antigravity-cli/settings.json"
      jq=${lib.getExe pkgs.jq}
      if [ -z "''${DRY_RUN:-}" ] && [ -f "$target" ] && [ ! -L "$target" ] && "$jq" -es '
        length == 1 and (
          .[0].statusLine as $hook
          | ($hook | type == "object" and keys == ["command", "stack_with_default", "type"])
            and $hook.type == "command" and $hook.stack_with_default == true
            and ($hook.command | type == "string" and test("^sh /nix/store/[a-z0-9]{32}-usage-limits/helpers/agy-statusline[.]sh$"))
        )
      ' "$target" >/dev/null 2>&1; then
        tmpFile=$(mktemp "$target.XXXXXX")
        trap 'rm -f -- "$tmpFile"' EXIT
        "$jq" 'del(.statusLine)' "$target" > "$tmpFile"
        run mv -T -- "$tmpFile" "$target"
      fi
    )
  '';
}
