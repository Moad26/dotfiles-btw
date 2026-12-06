{
  config,
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}:

let
  dotfiles = "${config.home.homeDirectory}/dotfiles";
  symlink = config.lib.file.mkOutOfStoreSymlink;

  heroic = pkgs.heroic.override {
    extraPkgs =
      pkgs': with pkgs'; [
        gamescope
        gamemode
      ];
  };

  configs = {
    btop = "btop/.config/btop";
    otter-launcher = "otter-launcher/.config/otter-launcher";
    fastfetch = "fastfetch/.config/fastfetch";
    # fish      = "fish/.config/fish";
    foot = "foot/.config/foot";
    # ghostty   = "ghostty/.config/ghostty";
    kitty = "kitty/.config/kitty";
    # lazygit   = "lazygit/.config/lazygit";
    mpv = "mpv/.config/mpv";
    niri = "niri/.config/niri";
    nvim = "nvim/.config/nvim";
    scripts = "scripts/.config/scripts";
    swaylock = "swaylock/.config/swaylock";
    # swaync = "swaync/.config/swaync";
    # tmux = "tmux/.config/tmux";
    waybar = "waybar/.config/waybar";
    # wofi      = "wofi/.config/wofi";
    # yazi      = "yazi/.config/yazi";
    # zed       = "zed/.config/zed";
    wallust = "wallust/.config/wallust";
    mako = "mako/.config/mako";
    opencode = "opencode/.config/opencode";
    mango = "mango/.config/mango";
    qt6ct = "qt6ct/.config/qt6ct";
    helix = "helix/.config/helix";
    fsel = "fsel/.config/fsel";
    "starship.toml" = "starship/.config/starship/starship.toml";

  };
in
{
  home = {
    username = "mouaad";
    homeDirectory = "/home/mouaad";
    stateVersion = "26.05";

    file.".agents/skills".source = "${inputs.antigravity-skills}/skills";

    # ── User packages ────────────────────────────────────────────
    packages = with pkgs; [
      xwayland-satellite
      # terminal tools
      wallust
      kitty
      foot
      lazygit
      neovim
      helix
      vis
      btop
      ripgrep
      fd
      # fzf
      # zoxide
      eza
      bat
      tree
      unzip
      jq
      inputs.fsel.packages.${pkgs.stdenv.hostPlatform.system}.default
      awww
      fastfetch
      alsa-utils
      chafa
      wl-clipboard
      inputs.otter-launcher.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs-unstable.opencode
      pkgs-unstable.opencode-desktop
      snip # for opencode
      unrar
      (nvtopPackages.nvidia.override { intel = true; })
      aria2
      motrix
      inputs.lucida-downloader.packages.${pkgs.stdenv.hostPlatform.system}.default
      ffmpeg
      powertop
      bibata-cursors
      adwaita-icon-theme
      papirus-icon-theme
      xdg-desktop-portal-wlr
      wlr-randr
      openrgb

      #k8s temp
      # minikube
      # kubectl
      # kind

      # for waybar niri
      brightnessctl
      nwg-displays
      wifitui
      bluetui
      mako
      libnotify
      pavucontrol
      qt6Packages.qt6ct

      # dev
      pkgs-unstable.devenv
      direnv
      nix-direnv
      gh

      heroic
      mangohud

      # apps
      vscodium
      obsidian
      telegram-desktop
      vlc
      firefox
      inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
      easyeffects
      inputs.helium-flake.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs-unstable.godot
      inputs.sonora.packages.${pkgs.stdenv.hostPlatform.system}.default
      inputs.ytm-rs.packages.${pkgs.stdenv.hostPlatform.system}.default
      pkgs-unstable.vesktop

      pkgs-unstable.proton-vpn
      qbittorrent
      tauon
      mpv
      pcmanfm
      libreoffice-qt

      #something ig
      # waybar
      inputs.waybar.packages.${pkgs.stdenv.hostPlatform.system}.default
      # swaynotificationcenter
      swayidle
      # swaylock
      swaylock-effects
      gammastep
      grim
      slurp
      swappy

      gcc
      #nvim lsp and linters/formatters
      nil
      gopls
      golangci-lint
      gofumpt
      gotools
      golines
      delve

      basedpyright
      ruff
      tree-sitter
      luarocks

      nixfmt
      statix
      deadnix
      lua-language-server
      clang-tools
      vscode-langservers-extracted
      typescript-language-server
      bash-language-server
      marksman
      buf
      tinymist
      tailwindcss-language-server
      svelte-language-server
      emmet-language-server
      docker-compose-language-service
      dockerfile-language-server

      prettier
      stylua
      shfmt
      taplo
      typstyle

      eslint_d
      shellcheck
      hadolint
      markdownlint-cli

      zathura

      #upkgs-unstable
      pkgs-unstable.antigravity-ide
    ];

    sessionVariables = {
      EDITOR = "nvim";
      FZF_DEFAULT_OPTS = "--height 40% --layout=reverse --border";
      # STARSHIP_CONFIG = pkgs.lib.mkForce "${config.home.homeDirectory}/.config/starship/starship.toml";
    };

    sessionPath = [
      "$HOME/go/bin"
      "$HOME/.config/scripts"
      "$HOME/.local/bin"
      "$HOME/.krew/bin"
      "$HOME/.config/scripts"
    ];

    file.".steam/root/compatibilitytools.d/Proton-GE".source = pkgs.proton-ge-bin.steamcompattool;
  };

  systemd.user.services.aria2 = {
    Unit.Description = "aria2 download daemon";
    Service.ExecStart = "${pkgs.aria2}/bin/aria2c --enable-rpc --rpc-listen-all=false --dir=${config.home.homeDirectory}/Downloads --continue=true --max-connection-per-server=16 --split=16";
    Install.WantedBy = [ "default.target" ];
  };

  services.cliphist.enable = true;
  programs.tmux = {
    enable = true;

    prefix = "C-s";
    mouse = true;
    keyMode = "vi";
    baseIndex = 1;
    terminal = "tmux-256color";

    plugins = with pkgs.tmuxPlugins; [
      vim-tmux-navigator
      dotbar
    ];
    extraConfig = builtins.readFile ../tmux/.config/tmux/tmux.conf;
  };

  programs.claude-code = {
    enable = true;
    package = pkgs-unstable.claude-code;
  };

  programs.fish = {
    enable = true;
    interactiveShellInit = ''
      set -g fish_greeting
      set -g fish_key_bindings fish_hybrid_key_bindings
      bind \cp up-or-search
      bind \cn down-or-search

      devenv hook fish | source
    '';
    shellAbbrs = {
      ls = "eza --color --icons --group-directories-first";
      ll = "eza -la --icons --group-directories-first";
      v = "nvim";
      c = "clear";
      cat = "bat";
      k = "kubectl";
      # nrs = "sudo nixos-rebuild switch --flake ~/dotfiles/nixos#legion";
      nrs = "nh os switch";
      cb = "cliphist list | fzf | cliphist decode | wl-copy";
      fnt = "fc-list : family | sort -u | grep Nerd";
    };
    functions.dt = ''
      cp -n ~/dotfiles/nixos/templates/devenv/$argv[1]/devenv.{nix,yaml} .
      and devenv allow
    '';
  };

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  programs.starship = {
    enable = true;
    # configPath = "${config.xdg.configHome}/starship/starship.toml";
  }; # auto-adds fish integration, no manual `source`
  programs.zoxide.enable = true; # same — enableFishIntegration defaults to true
  programs.fzf.enable = true;

  # programs.neovim = {
  #   defaultEditor = true; # Sets the $EDITOR environment variable
  #   };

  programs.git = {
    enable = true;
    settings = {
      user.name = "Moad26";
      user.email = "moad2632005@gmail.com";
      init.defaultBranch = "main";
      pull.rebase = false;
    };
  };

  xdg.configFile = builtins.mapAttrs (name: subpath: {
    source = symlink "${dotfiles}/${subpath}";
    # recursive = true;
  }) configs;
  programs.home-manager.enable = true;
}
