{ pkgs, ... }:

let
  nixpkgsRev = "d9c0b9d611277e42e6db055636ba0409c59db6d2";

  nixpkgsTarball = fetchTarball {
    url = "https://github.com/NixOS/nixpkgs/archive/${nixpkgsRev}.tar.gz";
    sha256 = "0xlxlvabnbpl1jrwkrnl6vq3ql2r8klb2h2vcdjk3iz3b07nhliq";
  };

  pinnedPkgs = import nixpkgsTarball {
    system = pkgs.stdenv.hostPlatform.system;
    config = {};
  };

  myEclipse = pinnedPkgs.eclipses.eclipseWithPlugins {
    eclipse = pinnedPkgs.eclipses.eclipse-jee;
    jvmArgs = [
      "-Xms2g"
      "-Xmx4g"
      "-XX:+UseG1GC"
      "-XX:MaxGCPauseMillis=200"
      "-XX:+UseStringDeduplication"
    ];
  };
in
{
  environment.systemPackages = [ myEclipse ];
}

