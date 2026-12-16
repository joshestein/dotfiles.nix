{ lib, pkgs, ... }:
{
  programs.atuin = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.bat = {
    enable = true;
    config.theme = "gruvbox-dark";
  };

  programs.delta = {
    enable = true;
    enableGitIntegration = true;
  };

  programs.eza = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
    changeDirWidget.command = "fd --type d --hidden --follow";
    defaultCommand = "fd --hidden --follow";
    fileWidget.command = "fd --hidden --follow";
    historyWidget.command = ""; # Atuin owns Ctrl-R
    tmux = { enableShellIntegration = true; };
  };

  programs.kitty = {
    enable = false;
    shellIntegration = { enableZshIntegration = true; };
    themeFile = "gruvbox-dark";
  };

  programs.pyenv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.tmux = {
    enable = true;
    plugins = [
      pkgs.tmuxPlugins.resurrect
    ];
    extraConfig = builtins.readFile ../config/tmux/tmux.conf;
  };

  programs.yazi = {
    enable = true;
    package = pkgs.unstable.yazi;
    # Keep the own `y` function in config/shell/functions.zsh
    enableZshIntegration = false;
    # Plugins from the same nixpkgs as the yazi binary, so they stay in sync
    plugins = {
      inherit (pkgs.unstable.yaziPlugins) full-border smart-enter smart-paste;
    };
  };

  programs.zsh = {
    enable = true;
    initContent = builtins.readFile ../config/.zshrc;
    profileExtra = lib.optionalString pkgs.stdenv.hostPlatform.isDarwin ''
      eval "$(/opt/homebrew/bin/brew shellenv)"
    '';
    autosuggestion = { enable = true; };
    enableCompletion = true;
    syntaxHighlighting = { enable = true; };
  };
}
