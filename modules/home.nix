{ config, lib, pkgs, username, homeDirectory, ... }:

{
  home.username = username;
  home.homeDirectory = homeDirectory;

  # Home Manager needs a bit of information about you and the
  # paths it should manage.
  home.stateVersion = "25.05";

  home.shellAliases = {
      c = "claude --dangerously-skip-permissions";
      cat = "lscat";
      hg = "history | grep";
      l = "lscat";
      ll = "eza --long --git --hyperlink";
      lt = "eza --tree --hyperlink";
      md = "mkcdir";
      nb = "npm run build";
      ni = "npm install";
      ns = "npm start";
      s = "kitten ssh";
      sv = "sudoedit";
      yt = "yt-dlp";
      v = "nvim";

      # Python stuff
      activate = "source .venv/bin/activate";
      p = "python";
      pip = "uv pip";
      venv = "uv venv && source .venv/bin/activate";

      # git
      g = "git";
      ga = "git add";
      gaa = "git add all";
      gc = "git clone";
      gcmsg = "git commit -m";
      gcm = "git commit -m";
      gca = "git commit --amend";
      gco = "git checkout";
      gf = "git fetch";
      gp = "git push";
      gpu = "git pull";
      gst = "git status";
      glog = "git log --oneline --decorate --graph";
      gloga = "git log --oneline --decorate --graph --all";

      bc = "bc -ql";
      cp = "cp -iv";
      df = "df -h";
      free = "free -h";
      grep = "grep --color=auto";
      mv = "mv -iv";
      rm = "rm -i";

      "..." = "../..";
      "...." = "../../..";
      "....." = "../../../..";
  } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
      pbcopy = "xclip -selection clipboard";
      pbpaste = "xclip -selection clipboard -o";
  };

  home.sessionPath = [
    "$HOME/.local/share/nvim/mason/bin/" # All the LSPs live here
    "$HOME/.volta/bin"
    "$HOME/.local/bin"
    "$HOME/.local/share/JetBrains/Toolbox/apps/intellij-idea-ultimate/bin/"
    "$HOME/.local/share/JetBrains/Toolbox/apps/pycharm-professional/bin/"
    "$HOME/.local/share/JetBrains/Toolbox/apps/webstorm/bin/"
    "$HOME/.config/emacs/bin" # doom
    "$HOME/.emacs.d/bin" # doom
  ] ++ lib.optionals pkgs.stdenv.hostPlatform.isDarwin [
    "$HOME/.docker/bin" # docker
    "$HOME/Applications/flameshot.app/Contents/MacOS"
    "/Applications/kitty.app/Contents/MacOS" # kitty, kitten
    "$HOME/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS" # rex CLI, same build as the running Rex server
    "/opt/homebrew/opt/postgresql@17/bin"
  ];

  home.sessionVariables = {
    XDG_CONFIG_HOME = "$HOME/.config";
    XDG_DATA_HOME = "$HOME/.local/share";
    XDG_CACHE_HOME = "$HOME/.cache";

    EDITOR = "nvim";
    VISUAL = "nvim";

    PAGER = "less";
    LESS = "-R";
    LESS_ADVANCED_PREPROCESSOR = "yes";
    LANG = "en_US.UTF-8";
    LC_ALL = "en_US.UTF-8";

    MANPAGER="sh -c 'col -bx | bat -l man -p'";
    MANROFFOPT="-c";

    # Volta manages pnpm as a tool, so pnpm runs with each project's pinned Node.
    VOLTA_FEATURE_PNPM = "1";
  } // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
    GOKU_EDN_CONFIG_FILE = "$HOME/.config/karabiner/karabiner.edn";
  };

  # Volta writes absolute /nix/store symlinks for its shims, which dangle as
  # soon as nixpkgs bumps volta and the old store path is garbage collected.
  # Repoint them on every switch so they track the installed volta. Volta still
  # decides which shims exist (via `volta install`); nix only fixes the target.
  home.activation.voltaShims = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for f in "$HOME"/.volta/bin/*; do
      [ -L "$f" ] && run ln -sfn ${pkgs.volta}/bin/volta-shim "$f"
    done
  '';

  # Default-app associations. Config lives in config/duti/duti.conf
  home.activation.duti = lib.hm.dag.entryAfter [ "writeBoundary" ] (lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
    run ${pkgs.duti}/bin/duti "$HOME/.config/duti/duti.conf"
  '');

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  fonts.fontconfig.enable = true;

  xdg.configFile = 
    let
      shared = [
        "atuin"
        "doom"
        "ideavim"
        "kitty"
        "nvim"
        "ruff"
        "shell"
        "yazi"
      ];

      darwin = [
        "aerospace"
        "duti"
        "karabiner"
      ];

      linux = [
        "i3"
        "i3status"
        "kmonad"
        "redshift"
        "zathura"
      ];

      mkFileSet = files: 
        lib.attrsets.listToAttrs (map
          (name: {
            inherit name;
            value = {
              source = ../config/${name};
              force = true;
              recursive = true;
            };
          })
          files);

    in
      mkFileSet shared //
      (lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin (mkFileSet darwin)) //
      (lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux (mkFileSet linux));

  imports = [ ./fd.nix ./git.nix ./packages.nix ./programs.nix ];
}

