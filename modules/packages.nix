{ lib, pkgs, ... }: {
  home.packages = [
    pkgs.aspell
    pkgs.aspellDicts.en
    pkgs.beamMinimal28Packages.elixir_1_19
    pkgs.caddy
    pkgs.coreutils
    pkgs.curl
    pkgs.deno
    pkgs.ffmpeg
    pkgs.unstable.git-credential-manager # not cached in stable, builds dotnet from source
    pkgs.glow # Markdown preview
    pkgs.unstable.gh
    pkgs.go
    pkgs.imagemagick
    pkgs.jq
    pkgs.mosh
    pkgs.neovim
    pkgs.nerd-fonts.atkynson-mono
    pkgs.nerd-fonts.droid-sans-mono
    pkgs.poppler # PDF preview
    pkgs.qpdf
    pkgs.ripgrep
    pkgs.rsync
    pkgs.rustup
    pkgs.shellcheck
    pkgs.tree-sitter # nvim-treesitter compiles parsers with this
    pkgs.typescript
    pkgs.uv
    pkgs.volta
    # pkgs.vscode
    pkgs.unstable.yt-dlp-light
    # pkgs.zoom-us

    # pyenv dependencies
    pkgs.openssl
    pkgs.readline
    pkgs.sqlite
    pkgs.xh # HTTPie alternative
    pkgs.xz
    pkgs.zlib
    pkgs.tcl
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    # pkgs.appcleaner
    # pkgs.karabiner-elements
    pkgs.duti
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isLinux [
    # GUI apps: installed as Homebrew casks on darwin (see darwin.nix)
    pkgs.unstable.google-chrome
    pkgs.unstable.obsidian
    pkgs.unstable.signal-desktop
    pkgs.unstable.slack
    pkgs.unstable.spotify

    pkgs.acpilight
    pkgs.bluez
    pkgs.bluez-tools
    pkgs.blueman
    pkgs.firefox
    pkgs.flameshot
    pkgs.hunspell
    pkgs.hunspellDicts.en_US-large
    pkgs.hunspellDicts.en_GB-large
    pkgs.jetbrains-toolbox
    pkgs.libreoffice-qt
    pkgs.libcanberra-gtk3 # needed for some GTK things (e.g. redshift-gtk)
    pkgs.kmonad
    pkgs.mesa
    pkgs.pavucontrol
    pkgs.pulseaudioFull
    pkgs.playerctl
    pkgs.redshift
    pkgs.udiskie
    pkgs.unzip
    pkgs.vlc
    pkgs.xss-lock
    pkgs.zathura
  ];
}
