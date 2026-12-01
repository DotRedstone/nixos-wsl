# ---
# Module: Antigravity Tools Package
# Description: Antigravity multi-account manager packaged from upstream AppImage
# Scope: Home Manager
# Notes:
# - 上游只发布 .deb/.rpm/.AppImage，这里使用 appimageTools.wrapType2 封装。
# - 版本升级时需同步更新 version 与 hash。
# ---

{ pkgs }:
let
  pname = "antigravity-tools";
  # 此预览版包含账号切换后会话状态回退的修复。
  version = "5.0.5-beta.8";

  src = pkgs.fetchurl {
    url = "https://github.com/lbjlaq/Antigravity-Manager/releases/download/v${version}/Antigravity.Tools_${version}_amd64.AppImage";
    hash = "sha256-Y0H+4vtIdSM+ciugH4c2pAARNWKEQ/dyzUXu/XHolK8=";
  };

  extracted = pkgs.appimageTools.extract {
    inherit pname version src;
  };
in
pkgs.appimageTools.wrapType2 {
  inherit pname version src;

  # 将 AppIndicator 放入 AppImage 的 FHS 环境，供 Wayland 托盘探测。
  extraPkgs = pkgs: [
    pkgs.libgpg-error
    pkgs.libayatana-appindicator
  ];

  extraInstallCommands = ''
    install -m 444 -D "${extracted}/Antigravity Tools.desktop" \
      $out/share/applications/antigravity-tools.desktop
    install -m 444 -D "${extracted}/antigravity-tools.png" \
      $out/share/icons/hicolor/512x512/apps/antigravity-tools.png
  '';
}
