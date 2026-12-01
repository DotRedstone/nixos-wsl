# ---
# Module: Ovis Companion Server
# Description: 打包 Ovis 发布资产并通过 systemd 用户服务连接 Herdr Core
# Scope: Home Manager
# Notes:
# - Ovis 的 Bun 单文件二进制依赖 system/nix-ld.nix 提供的动态加载器。
# ---

{ config, lib, pkgs, profile, ... }:
let
  version = "0.5.13";
  release = "https://github.com/devswha/ovis/releases/download/v${version}";

  serverBin = pkgs.fetchurl {
    url = "${release}/ovis-server-linux-x64";
    sha256 = "5e751a540bfdf24f183c08c1d180a00d91ebabebfafa612fcd764ebc7b6f4eae";
  };

  distArchive = pkgs.fetchurl {
    url = "${release}/ovis-dist.tar.gz";
    sha256 = "e33c92a0b62beb86fc5d5c285bb2a15db20b6200de6daaa110a5c8e39a557eac";
  };

  ptySidecar = pkgs.fetchurl {
    url = "${release}/ovis-pty-sidecar-linux-x64";
    sha256 = "187e1cf568862d90448efac0546561ebad2944ee52bf97d2894db08e35c3e67e";
  };

  acpKeeper = pkgs.fetchurl {
    url = "${release}/ovis-acp-keeper-linux-x64";
    sha256 = "485c40eef2b4cba374293471a3c2d0d0882bed147cb8b814a4ad965db3b4308d";
  };

  license = pkgs.fetchurl {
    url = "https://raw.githubusercontent.com/devswha/ovis/v${version}/LICENSE";
    sha256 = "adf73f123ae2cb21845c459d25df12b8c7988fa258bf606a543fd1f4b22ff4ab";
  };

  # Bun single-file executable 禁止 strip / patchelf，否则内嵌资源索引会损坏
  ovisUnwrapped = pkgs.stdenvNoCC.mkDerivation {
    pname = "ovis-unwrapped";
    inherit version;
    dontUnpack = true;
    dontStrip = true;
    dontPatchELF = true;
    dontFixup = true;

    nativeBuildInputs = [ pkgs.gnutar pkgs.gzip ];

    installPhase = ''
      mkdir -p $out/libexec/ovis/dist
      install -m755 ${serverBin} $out/libexec/ovis/ovis-server
      install -m755 ${ptySidecar} $out/libexec/ovis/ovis-pty-sidecar
      install -m755 ${acpKeeper} $out/libexec/ovis/ovis-acp-keeper
      install -Dm644 ${license} "$out/share/licenses/ovis/LICENSE"

      tmpdir=$(mktemp -d)
      tar -xzf ${distArchive} -C "$tmpdir"
      if [ -f "$tmpdir/dist/index.html" ]; then
        cp -r "$tmpdir/dist/." $out/libexec/ovis/dist/
      elif [ -f "$tmpdir/index.html" ]; then
        cp -r "$tmpdir/." $out/libexec/ovis/dist/
      else
        echo "Unexpected ovis-dist layout:" >&2
        find "$tmpdir" -maxdepth 3 >&2
        exit 1
      fi
    '';
  };

  ovis = pkgs.writeShellScriptBin "ovis" ''
    export PATH="$HOME/.local/bin:${config.home.profileDirectory}/bin:$PATH:${lib.makeBinPath [
      pkgs.herdr-core
      pkgs.git
      pkgs.openssh
      pkgs.curl
      pkgs.procps
      pkgs.coreutils
      pkgs.bash
    ]}"
    export HOST="''${HOST:-127.0.0.1}"
    export OVIS_RUNTIME="''${OVIS_RUNTIME:-herdr-core}"
    export OVIS_HC_BIN="''${OVIS_HC_BIN:-${pkgs.herdr-core}/bin/hc}"
    export OVIS_AUTO_UPDATE="''${OVIS_AUTO_UPDATE:-0}"
    export OVIS_PTY_SIDECAR_BIN="''${OVIS_PTY_SIDECAR_BIN:-${ovisUnwrapped}/libexec/ovis/ovis-pty-sidecar}"
    export OVIS_ACP_KEEPER_BIN="''${OVIS_ACP_KEEPER_BIN:-${ovisUnwrapped}/libexec/ovis/ovis-acp-keeper}"
    export HERDR_PLUGIN_CONFIG_DIR="''${HERDR_PLUGIN_CONFIG_DIR:-$HOME/.config/ovis}"
    export HERDR_PLUGIN_STATE_DIR="''${HERDR_PLUGIN_STATE_DIR:-$HOME/.local/state/ovis}"
    mkdir -p -m 700 "$HERDR_PLUGIN_CONFIG_DIR" "$HERDR_PLUGIN_STATE_DIR"
    exec "${ovisUnwrapped}/libexec/ovis/ovis-server" plugin "$@"
  '';
in lib.mkIf (profile.enableOvis or true) {
  home.packages = [ ovis ];

  systemd.user.services.ovis = {
    Unit = {
      Description = "Ovis companion server on herdr-core";
      Requires = [ "herdr-core.service" ];
      After = [ "herdr-core.service" ];
    };

    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${ovis}/bin/ovis start";
      ExecStop = "${ovis}/bin/ovis stop";
      TimeoutStartSec = 120;
      UMask = "0077";
    };

    Install.WantedBy = [ "default.target" ];
  };
}
