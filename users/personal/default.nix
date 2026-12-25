{
  config,
  pkgs,
  osConfig,
  ...
}@inputs:

{
  imports = [
    ../../modules/user/nixGL
    ../../modules/user/kubernetes
    ../../modules/user/xmonad
    ../../modules/user/picom
    ../../modules/user/social
    ../../modules/user/gtk
    ../../modules/user/kitty
    ../../modules/user/betterlockscreen
    ../../modules/user/rofi
    ../../modules/user/file-manager
    ../../modules/user/vlc
    ../../modules/user/chromium
    ../../modules/user/dropbox
    ../../modules/user/vscode
    ../../modules/user/blugon
    ../../modules/user/basic-tools
    ../../modules/user/libation
    ../../modules/user/auto-start
    ../../modules/user/blueman-autostart
    # Currently broken due to change in GI.Gdk dependency
    #../../modules/user/deadd
    ../../modules/user/ausweisapp
    ../../modules/user/keepassxc
    ../../modules/user/libreoffice
    ../../modules/user/gwe
    ../../modules/user/xdg-portal
    ../../modules/user/email
    ../../modules/user/zsh
    ../../modules/user/neovim
    ../../modules/user/joystickwake
    ../../modules/user/pay-respects
    ../../modules/user/nixfmt
    ../../modules/user/oh-my-posh
    ../../modules/user/hyprland/all.nix
    ../../modules/user/fancy-shell
    ../../modules/user/mergiraf
    ../../modules/user/difftastic
    ../../modules/user/graphic-design-tools
    ../../modules/user/blender
    ../../modules/user/yubikey/git-multi-sign.nix
    ../../modules/user/nh

    ./fonts
  ];

  # Let Home Manager install and manage itself.
  programs.home-manager.enable = true;

  programs.fzf = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.git = {
    enable = true;

    signing.signByDefault = true;

    settings = {
      # Our state version is too old, so we set the setting directly rather than using `programs.git.signing`
      gpg.format = "ssh";

      pull.rebase = true;
      
      core.editor = "vim";
      core.autocrlf = "input";

      column.ui = "auto";
      branch.sort = "-committerdate";
      tag.sort = "version:refname";
      init.default = "main";

      diff = {
        algorithm = "histogram";
        colorMoved = "plain";
        mnemonicPrefix = true;
        renames = true;
      };

      push = {
        default = "simple";
        autoSetupRemote = true;
        followTags = true;
      };

      fetch = {
        prune = true;
        pruneTags = true;
        all = true;
      };

      rerere = {
        enabled = true;
        autoupdate = true;
      };

      rebase = {
        autoSquash = true;
        autoStash = true;
        updateRefs = true;
      };

      commit.verbose = true;
      help.autocorrect = true;

      alias = {
        quicklog = "log --oneline --graph --decorate";
        fpush = "push --force-with-lease --force-if-includes";
        ffmerge = "merge --ff-only";
        fap = "fetch --all --prune";
        rip = "!f() { git rebase -i --autosquash --autostash `git merge-base HEAD \${1:-origin/HEAD}`; }; f";
        alias = "config --get-regexp 'alias.*'";
        reuse = "commit --reset-author --no-edit -C";
      };

      user = {
        email = "pepper@bronze-deer.de";
        name = "Joel Pepper";
      };
    };
  };

  # Configure direnv and nix-direnv
  programs.direnv = {
    enable = true;
    nix-direnv = {
      enable = true;
    };
  };

  xsession.numlock.enable = true;

  # Under wayland the automatic cloning of layout from the machine can get confused, so take it from the osConfig directly if available
  home.keyboard.layout = osConfig.services.xserver.xkb.layout or null;

  # Import allowed Yubikeys for sudo and login
  home.file.u2fkeys = {
    source = pkgs.replaceVars ./u2f_keys { user = config.home.username; };
    target = ".config/Yubico/u2f_keys";
  };

  home.file.sshKeys = {
    source = ./.ssh;
    # For some reason home-manager struggles with linking into .ssh (likely due to generating and linking .ssh/config)
    # Since we auto discover these keys anyway, inserting another subfolder should not pose a problem
    target = ".ssh/keys";
    recursive = true;
  };

  programs.ssh = {
    enable = true;
    # Default config now goes into the "*" matchBlock instead
    enableDefaultConfig = false;

    settings = {
      "*" = {
        controlMaster = "auto";
        # Force the path to use the hash of %r%h%p, this avoids overrunning the 108 byte limite for the control path with expecially long hosts
        controlPath = "~/.ssh/master-%C";
      };
      "github.com" = {
        user = "git";
      };
    };
  };

  programs.zsh.initContent = ''
    # Load all _sk ssh keys at shell start
    # they don't need passwords to unlock since they are used interactively with the security key
    # This allows us to use multiple alternative ssh keys depending on which security key is plugged in
    find ~/.ssh/ -name '*_sk' | xargs ssh-add
  '';

  # This value determines the Home Manager release that your
  # configuration is compatible with. This helps avoid breakage
  # when a new Home Manager release introduces backwards
  # incompatible changes.
  #
  # You can update Home Manager without changing this value. See
  # the Home Manager release notes for a list of state version
  # changes in each release.
  home.stateVersion = "22.05";
}
