{ pkgs, config, ... }:

{
  home = {
    packages = [
      pkgs.nmap
      pkgs.zip
      pkgs.unzip
      pkgs.gnumake
      pkgs.gcc
      pkgs.htop
      pkgs.flameshot
      pkgs.nixfmt
      pkgs.nix-index
      pkgs.hydra-check
      pkgs.fzf
      pkgs.kubectl
      pkgs.kubectx
      pkgs.kubernetes-helm
      pkgs.k9s
      pkgs.manix
      pkgs.taskwarrior3
    ];
    sessionVariables = {
      # https://github.com/alacritty/alacritty/issues/3360
      TERM = "xterm-256color";
    };
    sessionPath = [
      "$HOME/.local/bin"
    ];
  };

  programs = {
    # Let Home Manager install and manage itself.
    home-manager.enable = true;

    starship = {
      enable = true;
      enableBashIntegration = true;
    };

    direnv = {
      enable = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
    };

    bash = {
      enable = true;
      bashrcExtra = builtins.readFile ../modules/bash/bashrc + ''
        if [[ -e "$HOME/.nix-profile/etc/profile.d/nix.sh" ]]; then
          . "$HOME/.nix-profile/etc/profile.d/nix.sh"
        fi
      '';
      shellAliases = {
        "l" = "ls -lah";
      };
    };

    vim = {
      enable = true;
      extraConfig = builtins.readFile ../modules/vim/vimrc;
      plugins = [
        pkgs.vimPlugins.YouCompleteMe
        pkgs.vimPlugins.syntastic
        pkgs.vimPlugins.vim-flake8
        pkgs.vimPlugins.nerdtree
        pkgs.vimPlugins.vim-airline
        pkgs.vimPlugins.gruvbox
        pkgs.vimPlugins.vim-nix
      ];
    };

    git = {
      enable = true;
      settings = {
        user = {
          name = "Radosław Szamszur";
          email = "github@rsd.sh";
        };
        init = {
          defaultBranch = "master";
        };
        core = {
          commentchar = "$";
          editor = "vim";
        };
      };
    };
  };
}
