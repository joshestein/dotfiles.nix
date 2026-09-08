# Home-manager stuff that should only be applied on Linux
{ config, lib, pkgs, ... }:

{
  # Weekly Nix garbage collection via a systemd --user timer. Prunes
  # generations older than 30 days across the user's profiles (home-manager,
  # profile, channels — all under ~/.local/state/nix/profiles) and collects
  # the freed store paths. Store optimisation is intentionally left off since
  # it adds per-path overhead to every `home-manager switch`.
  nix.gc = {
    automatic = true;
    frequency = "weekly";
    options = "--delete-older-than 30d";
    randomizedDelaySec = "45min";
  };

  home.file = {
    ".local/bin" = {
      source = ../scripts;
      recursive = true;
    };
  };

  systemd.user.services = {
    playerctld = {
      Unit = {
        Description = "Keep track of media player activity";
      };

      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.playerctl}/bin/playerctld daemon";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };

  };
}
