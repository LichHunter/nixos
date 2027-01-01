{ inputs, config, lib, pkgs, username, ... }:

{
  home = {
    stateVersion = "25.11";
    username = username;
    homeDirectory = "/home/${username}";
    # omo (OmO Native) anonymous telemetry off
    sessionVariables.OMO_DISABLE_TELEMETRY = "1";
  };

  # devenv's nushell auto-activation hook, generated from the installed devenv
  # so it never goes stale. nixpkgs' devenv doesn't ship it in a vendor
  # autoload dir, and a hand-saved copy from an older devenv called `exit`
  # inside a PWD hook, which nushell 0.117 rejects ("Exit doesn't catch
  # internally") when cd-ing out of a devenv project.
  xdg.configFile."nushell/autoload/devenv-hook.nu".source =
    pkgs.runCommand "devenv-hook.nu" { } ''
      HOME=$TMPDIR ${pkgs.devenv}/bin/devenv hook nu > $out
    '';

  dov = {
    shell = {
      zsh = {
        enable = true;
        shellAliases = {
          ll = "eza -al";
          sc = "source $HOME/.zshrc";
          psax = "ps ax | grep";
          cp = "rsync -ah --progress";
          nixos-build = "nixos-rebuild build --flake ~/nixos/#${username}";
          nixos-test = "sudo nixos-rebuild test --flake ~/nixos/#${username}";
          nixos-switch = "sudo nixos-rebuild switch --flake ~/nixos/#${username}";
          nixos-boot = "sudo nixos-rebuild boot --flake ~/nixos/#${username}";
        };
      };

      nu = {
        enable = true;
        carapace.enable = true;
        shellAliases = {
          ll = "eza -al";
          cp = "rsync -ah --progress";
          nixos-build = "nixos-rebuild build --flake ~/nixos/#${username}";
          nixos-test = "sudo nixos-rebuild test --flake ~/nixos/#${username}";
          nixos-switch = "sudo nixos-rebuild switch --flake ~/nixos/#${username}";
          nixos-boot = "sudo nixos-rebuild boot --flake ~/nixos/#${username}";
          fuck = "thefuck $\"(history | last 1 | get command | get 0)\"";
        };
      };

      addition = {
        starship.enable = true;
        oxidise.enable = true;
        tmux.enable = true;
        fzf.enable = true;
      };
    };

    browser.zen.enable = true;

    bar = {
      waybar.enable = false;
      noctalia.enable = true;
    };

    launcher.wofi.enable = true;

    kanshi.enable = true;

    terminal = {
      alacritty.enable = true;
      ghostty = {
        enable = true;
        shell = "${pkgs.nushell}/bin/nu";
      };
    };

    development = {
      vscode.enable = true;
      jetbrains.toolbox.enable = true;
    };

    notification.mako.enable = true;

    dynamic-theme = {
      enable = true;
      wallpaperRepo = "https://gitea.susano-homelab.duckdns.org/fujin/gruvbox-wallpapers.git";
    };
  };

  programs = {
    home-manager.enable = true;

    git = {
      enable = true;
      settings = {
        user = {
          name = "Alexander";
          email = "alexander0derevianko@gmail.com";
        };

        safe = {
          directory = ["/home/${username}/nixos-dotfiles" "/home/${username}/.cache/nix"];
        };
      };
    };
  };

  home.packages = with pkgs; [
    eza

    # if you enable gtk theames
    # this is needed to fix "error: GDBus.Error:org.freedesktop.DBus.Error.ServiceUnknown: The name ca.desrt.dconf was not provided by any .service files"
    dconf

    # Video player
    vlc

    # social
    telegram-desktop
    #thunderbird-latest
    element-desktop
    #teams-for-linux
    #webcord
    discord

    # development
    intellij-idea
    #jetbrains.webstorm
    #jetbrains.pycharm-community-src
    direnv
    devenv
    devpod
    tmux
    #bottles
    terraform
    kubectl
    kubectx
    ansible
    btop
    htop
    nvitop
    tree
    bruno

    #torrent
    qbittorrent

    #kdePackages.kate
    kdePackages.ark
    keepassxc
    #virt-manager
    vial #keyboard configurator
    #qmk
    google-chrome
    unzip
    proton-vpn

    #libreoffice
    grim
    slurp
    wl-clipboard
    #cloudflared
    kdePackages.okular #pdf tool
    kdePackages.gwenview # image viewer
    #nextcloud-client

    #music
    #mpd
    #mpv
    #mpc-cli
  ] ++ [
    inputs.thefuck.packages.${pkgs.stdenv.hostPlatform.system}.default
    inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.omo-ai
  ];

  # Stylix theming is driven by `dov.dynamic-theme` (hm-modules/theme),
  # which sets `enable`, `base16Scheme` and `polarity` + specialisations.
  # Here we only keep target overrides and the font set (moved from the
  # old NixOS-level stylix config).
  stylix = {
    targets = {
      kde.enable = false;
    };

    fonts = {
      serif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Serif";
      };

      sansSerif = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Sans";
      };

      monospace = {
        package = pkgs.dejavu_fonts;
        name = "DejaVu Sans Mono";
      };

      emoji = {
        package = pkgs.noto-fonts-color-emoji;
        name = "Noto Color Emoji";
      };
    };
  };

  # blutooth applet
  services.blueman-applet.enable = true;
}
