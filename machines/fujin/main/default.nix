{ inputs, config, lib, pkgs, pkgs-stable, username, extraHomeModules, ... }:

{
  imports = [
    ../../minimal.nix
    ../hardware-configuration.nix
    ../disko-config.nix

    #./sops.nix
  ];

  nixpkgs.overlays = [
    (import ./overlays/gcc-arm-embedded.nix)
    (import ./overlays/mtkclient.nix)
    (import ./overlays/ladybird.nix)
  ];

  security.pki.certificateFiles = [
    ./certs/homelab-com.pem
    ./certs/homelab-lan-chain.crt
  ];

  users.users.${username} = {
    description = "NixOS Omen Laptop";
    hashedPassword =
      "$6$5xuxfP8HapkkyDa5$qr2wkpibMaNSIiJIPojWC4CO1X31HNJZEfmYfReYrwOSoflf0rMrQk.EZj5uzh/K/NalQMnCiDcmvFBuf9a5p0";
    packages = with pkgs; [
      # thunar plugin to manager archives
      thunar-archive-plugin

      # Stow, to manage my doom emacs configs
      stow

      # split keyboard configuration managers
      vial
      via
      qmk

      ladybird
    ];

    shell = lib.mkForce pkgs.nushell;
  };

  # virtualisation.virtualbox.host.enable = true;
  # virtualisation.virtualbox.guest.enable = true;
  # virtualisation.virtualbox.guest.dragAndDrop = true;
  # users.extraGroups.vboxusers.members = [ "${username}" ];

  programs = {
    fuse.userAllowOther = true;

    nix-ld = {
      dev.enable = true;
      # Strata's released engine/Terminal are prebuilt ELFs: under the nix-ld
      # shim they need libstdc++ (the engine links it) and zlib.
      libraries = with pkgs; [ stdenv.cc.cc zlib ];
    };

    nm-applet.enable = true;

    gnupg.agent = {
      enable = true;
      enableSSHSupport = true;
    };
  };

  # Deduplicate identical memory pages (KSM) — pays off with same-base
  # VMs/containers from the Incus/Docker setup.
  hardware.ksm.enable = true;

  boot.loader.grub = {
    minegrub-theme = {
      enable = true;
      splash = "100% Flakes!";
      background = "background_options/1.8  - [Classic Minecraft].png";
      boot-options-count = 10;
    };
  };

  networking = {
    # OPNsense (192.168.100.1) runs Unbound with the homelab.lan overrides;
    # the old 192.168.1.x Pi-hole/router are gone and returned NXDOMAIN for
    # the local zone. 1.1.1.1 stays as a fallback if the firewall is down.
    nameservers = [
      "192.168.100.1" # OPNsense Unbound
      "1.1.1.1"
    ];
    dhcpcd.extraConfig = ''
      nohook resolv.conf
    '';
    networkmanager.enable = true;
  };

  ###
  # Thunar configurations
  ###
  programs.thunar.enable = true;
  programs.xfconf.enable = true; # needed to save preferences
  services.gvfs.enable = true; # Mount, trash, and other functionalities
  services.tumbler.enable = true; # Thumbnail support for images
  ###
  ###

  services.tailscale.enable = true;

  services.backlog = {
    enable = true;
    webUi.enable = true;
    mcp.enable = true;
    port = 48080;
    user = "${username}";
    group = "users";
    dataDir = "/home/fujin/.local/share/backlog";
  };

  # Keyboard configuraions
  services.udev = {

    packages = with pkgs; [
      qmk
      qmk-udev-rules # the only relevant
      qmk_hid
      via
      vial
    ]; # packages

  }; # udev

  dov = {
    development.emacs.enable = true;
    development.qoder = {
        enable = false;
        version = "1.19.2";
        hash = "sha256-/P3UStsRHKKWC1xET9SL23E0CUPxQ5DkmWFco+dH37A="; # nix store prefetch-file --json https://download.qoder.com/release/latest/qoder_amd64.deb | jq -r .hash
    };
    development.android.enable = true;

    virtualisation.docker.enable = true;
    virtualisation.incus.enable = true;

    window-manager.hypr.enable = true;

    display-manager.ly.enable = true;

    gaming.enable = true;

    yubikey.enable = true;

    # Qwen3-14B abliterated: uncensored, native tool calling. iq4_xs (8.2 GB)
    # keeps most layers on the 8 GB GPU; models are pulled manually:
    #   ollama pull richardyoung/qwen3-14b-abliterated:iq4_xs
    # ollama pinned to stable: unstable's CUDA stack isn't on the cache and
    # would rebuild locally; nixos-25.05's ollama-cuda substitutes.
    ollama = {
      enable = true;
      package = pkgs-stable.ollama-cuda;
    };
  };

  ###
  # Home Manger configuration
  ###
  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "backup";
    extraSpecialArgs = { inherit inputs username; };
    # Stylix is handled entirely at the Home Manager level (see
    # hm-modules/theme). Load the stylix HM module here so the `stylix`
    # option exists for fujin's home configuration.
    sharedModules = [
      inputs.stylix.homeModules.stylix
    ];

    users."${username}" = { imports = [ ./home.nix ] ++ extraHomeModules; };
  };

  # Home Manager's boot-time activation runs `dconf load` inside a throwaway
  # dbus-run-session. GIO would D-Bus-activate gvfsd there, and with no
  # XDG_RUNTIME_DIR it mounts gvfsd-fuse at ~/.gvfs; the bus then closes,
  # gvfsd-fuse segfaults and leaves a dead FUSE mount that breaks Thunar
  # ("Transport endpoint is not connected"). Keep GIO local-only there.
  systemd.services."home-manager-${username}".environment.GIO_USE_VFS = "local";

  fonts.packages = with pkgs;
    [
      noto-fonts
      noto-fonts-cjk-sans
      noto-fonts-color-emoji
      liberation_ttf
      fira-code
      fira
      fira-code-symbols
      mplus-outline-fonts.githubRelease
      dina-font
      proggyfonts
      emacs-all-the-icons-fonts
      emacs.pkgs.all-the-icons
      font-awesome_5
      source-code-pro
    ]
    # Skip rename aliases (e.g. monaspace -> monaspice): they point at another
    # font and warn when any attr but name/type/meta is read. A real font's
    # name is "nerd-fonts-<attr>-<version>".
    ++ lib.attrValues (lib.filterAttrs (attr: font:
      lib.isDerivation font
      && (builtins.parseDrvName font.name).name == "nerd-fonts-${attr}")
      pkgs.nerd-fonts);

  # DO NOT CHANGE AT ANY POINT!
  system.stateVersion = "25.11";
}
