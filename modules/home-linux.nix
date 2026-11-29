# Home-manager stuff that should only be applied on Linux
{ config, lib, pkgs, ... }:

{
  targets.genericLinux.enable = true;

  # Weekly Nix garbage collection via a systemd --user timer. Prunes
  # generations older than 30 days across the user's profiles (home-manager,
  # profile, channels — all under ~/.local/state/nix/profiles) and collects
  # the freed store paths. Store optimisation is intentionally left off since
  # it adds per-path overhead to every `home-manager switch`.
  nix.gc = {
    automatic = true;
    dates = [ "weekly" ];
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
    # Read-only: diffs installed pacman/AUR packages against
    # ../pacman/packages.txt and notifies on drift. Never installs or
    # modifies anything, so it never needs sudo (unlike the old
    # aur-packages service this replaces).
    pacman-audit = {
      Unit = {
        Description = "Audit installed pacman/AUR packages against manifest";
      };

      Service = {
        Type = "oneshot";
        ExecStart = "%h/.local/bin/pacman-audit.sh";
        # Drift is reported via exit code + notify-send, not a systemd failure.
        SuccessExitStatus = "1";
      };

      Install = {
        WantedBy = [ "default.target" ];
      };
    };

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
