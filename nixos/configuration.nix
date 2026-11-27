# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "America/Chicago";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  # You can disable this if you're only using the Wayland session.
  services.xserver.enable = true;

  # Enable the KDE Plasma Desktop Environment.
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    # jack.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # Enable fingerprint scanner
  services.fprintd = {
    enable = true;
    tod.enable = true;
    tod.driver = pkgs.libfprint-2-tod1-goodix;
  };

  # Enable hardware settings
  hardware = {

    # Enable graphical acceleration
    graphics = {
      enable = true;
      enable32Bit = true;
    };

    # Enabling bluetooth
    bluetooth = {
      enable = true;
      powerOnBoot = false;
      settings.General.Experimental = true;
    };

    # Enabling OpenCL
    amdgpu.opencl.enable = true;

  };

  # Defining physical actions for laptop power behavior
  services.logind.settings.Login = {

    # Defining power button actions
    HandlePowerKey = "hibernate";
    HandlePowerKeyLongPress = "poweroff";

    # Defining lid closing actions
    HandleLidSwitch = "hibernate";
    HandleLidSwitchDocked = "hibernate";
    HandleLidSwitchExternalPower = "suspend";
  };

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users."leo" = {
    isNormalUser = true;
    description = "Leo";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [
      kdePackages.kate
    #  thunderbird
    ];
  };

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # Deletion of generations older than 10
  boot.loader.systemd-boot.configurationLimit = 10;

  # Deletion of old generations
  nix.gc = {
    automatic = true;
    dates = "*-*-* 22:00:00";
    options = "--delete-older-than 28d";
  };

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [

    # Development packages
    pkgs.vim
    pkgs.wget
    pkgs.git
    pkgs.wine
    pkgs.zip
    pkgs.unzip
    pkgs.xhost

    # Coding/Code editting packages
    pkgs.vscode
    pkgs.jetbrains.idea

    # Social/Online packwages
    pkgs.flatpak
    pkgs.vesktop
    pkgs.steam
    pkgs.prismlauncher

    # File Editor/Viewer packages
    pkgs.libreoffice
    pkgs.vlc
    pkgs.pdfstudioviewer

    # Markup Language packages
    pkgs.obsidian
    pkgs.texstudio

    # Miscellaneous packages
    pkgs.kdePackages.plasma-thunderbolt
    pkgs.gnome-calculator
    pkgs.xdg-utils
  ];

  # Insecure Packages allowed in system profile
  nixpkgs.config.permittedInsecurePackages = [
    "electron-40.10.5"
  ];

  # Enabling additional settings
  nix.settings = {

    # Enabling experimental features
    experimental-features = ["nix-command" "flakes"];

    # wimpysworld adds Sidra (consult https://nix.wimpys.world/#sidra for help)
    extra-substituters = [ "https://nix.wimpys.world" ];
    extra-trusted-public-keys = [ "nix.wimpys.world-1:fphFHD2f+iEG5G81lFRgU84MB6N9ScHGFvB6D64tLmo=" ];
  };

  # Installing custom LibreWolf configuration
  programs.firefox = {
    enable = true;
    package = pkgs.librewolf;

    # Custom policies
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      Preferences = {

        # Custom privacy policies
        "cookiebanners.service.mode.privateBrowsing" = 2; # Block cookie banners in private browsing
        "cookiebanners.service.mode" = 2; # Block cookie banners
        "privacy.donottrackheader.enabled" = true;
        "privacy.fingerprintingProtection" = true;
        "privacy.resistFingerprinting" = true;
        "privacy.trackingprotection.emailtracking.enabled" = true;
        "privacy.trackingprotection.enabled" = true;
        "privacy.trackingprotection.fingerprinting.enabled" = true;
        "privacy.trackingprotection.socialtracking.enabled" = true;
      };

      # Custom extension installations
      ExtensionSettings = {

        # uBlock Origin
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          installation_mode = "force_installed";
          default_area = "navbar";
        };

        # Save Image As Type
        "SaveImageAsType@d7om.dev" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5177064/siat-20.3.2.xpi";
          installation_mode = "force_installed";
          default_area = "menupanel";
        };

        # Dark Reader
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5216111/darkreader-4.9.135.xpi";
          installation_mode = "force_installed";
          default_area = "navbar";
        };

        # ClearURLs
        "{74145f27-f039-47ce-a470-a662b129930a}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5286652/clearurls-1.28.0.xpi";
          installation_mode = "force_installed";
          default_area = "navbar";
        };

        # Auto Tab Discard
        "{c2c003ee-bd69-42a2-b0e9-6f34222cb046}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5111461/auto_tab_discard-0.7.7.xpi";
          installation_mode = "force_installed";
          default_area = "navbar";
        };

        # Return Youtube Dislike
        "{762f9885-5a13-4abd-9c77-433dcd38b8fd}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5222672/return_youtube_dislikes-4.1.7.xpi";
          installation_mode = "normal_installed";
          default_area = "menupanel";
        };

        # Bitwarden
        "{446900e4-71c2-419f-a6a7-df9c091e268b}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/5278513/bitwarden_password_manager-2026.11.0.xpi";
          installation_mode = "normal_installed";
          default_area = "navbar";
        };

        # Strongest Hoshiyomi's Theme (Hoshimachi Suisei Starry theme)
        "{86923c3b-9df5-45b6-a615-11df81365aaf}" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4586653/hoshimachi_suisei_starry_theme-1.0.xpi";
          installation_mode = "normal_installed";
        };
      };
    };

    # Adding in additional search engines
  };

  environment.etc."firefox/policies/policies.json".target = "librewolf/policies/policies.json";

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.05"; # Did you read the comment?

}
