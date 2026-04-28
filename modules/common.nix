{ hostName, inputs, lib, ... }:

{
  networking.hostName = lib.mkDefault hostName;
  time.timeZone = "Europe/Berlin";

  nix.settings = {
    experimental-features = [ "nix-command" "flakes" "auto-allocate-uids" ];

    max-jobs = "auto";
    cores = 0;

    keep-outputs = true;
    keep-derivations = true;

    log-lines = 50;
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  nix.registry.nixpkgs.flake = inputs.nixpkgs;
}

