{ pkgs, ... }:

let
  ideaWayland = pkgs.writeShellScriptBin "idea-oss-wayland" ''
    exec ${pkgs.jetbrains.idea-oss}/bin/idea-oss -Dawt.toolkit.name=WLToolkit "$@"
  '';
in
{
  environment.systemPackages = [
    ideaWayland

    (pkgs.makeDesktopItem {
      name = "idea-oss-wayland";
      desktopName = "IntelliJ IDEA OSS Wayland";
      exec = "${ideaWayland}/bin/idea-oss-wayland %f";
      icon = "idea-oss";
      terminal = false;
      categories = [ "Development" "IDE" ];
    })
  ];
}

