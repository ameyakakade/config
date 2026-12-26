# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, pkgs, lib,  ... }:

{

  services.logind.settings.Login = {
    HandlePowerKey     = "ignore";
    HandleSuspendKey   = "ignore";
    HandleHibernateKey = "ignore";
  };

  systemd.sleep.settings.Sleep = {
    AllowHibernation = "no";
    AllowHybridSleep = "no";
    AllowSuspend = "no";
    AllowSuspendThenHibernate = "no";
  };

  powerManagement.powerUpCommands = ''
  ${pkgs.hdparm}/bin/hdparm -B 254 /dev/sda
  '';

  # Use the systemd-boot EFI boot loader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Set your time zone.
  time.timeZone = "Asia/Kolkata";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_IN";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  services.tailscale.enable = true;

  services.navidrome = {
    enable = true;
    openFirewall = true;
    settings = {
      TranscodingCacheSize = "10GB";
      MusicFolder = "/home/ameya/Music/";
      Address = "0.0.0.0";
      PID.Album = "folder";
     };
  };


    # MOVE MUSIC FOLDER OUT OF MY HOME
  systemd.services.navidrome.serviceConfig = {
    ProtectHome = lib.mkForce false;
    BindReadOnlyPaths = [ "/home/ameya/Music" ];
  };

  services.desktopManager.plasma6.enable = true;
  services.displayManager.plasma-login-manager.enable = true;

  services.xserver = {
    enable = true;
    windowManager.i3.enable = true;
  };

  services.xrdp = {
    enable = true;
    defaultWindowManager = "i3";
    openFirewall = true;
  };

  services.pipewire.enable = true;
  security.rtkit.enable = true;

  services.displayManager = {
    #sddm = {
    #  enable         = true;
    #  wayland.enable = true;
    #  #package = pkgs.kdePackages.sddm;
    #  extraPackages = with pkgs; [kdePackages.qtmultimedia kdePackages.qt5compat];
    #  theme = "sddm-astronaut-theme";
    #};
    # sddm.settings = {
      # Theme = {
        # CursorTheme = "Bibata-Modern-Amber";
        # CursorSize = 24;
      # };
    # };
  };

  users.users."ameya" = {
    isNormalUser = true;
    description = "Ameya";
    extraGroups = [ "networkmanager" "wheel" ];
    packages = with pkgs; [];
  };

  users.users."avani" = {
    isNormalUser = true;
    description = "Avani";
    extraGroups = [];
    packages = [];
  };

  security.polkit.enable = true;
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (subject.user == "avani" &&
          action.id.indexOf("org.freedesktop.NetworkManager.") == 0) {
        return polkit.Result.NO;
      }
    });
    polkit.addRule(function(action, subject) {
      if (subject.user == "avani" &&
          /^org\.freedesktop\.login1\.(power-off|reboot|halt|suspend|hibernate)/.test(action.id)) {
        return polkit.Result.NO;
      }
    });
  '';
  
  users.defaultUserShell = pkgs.fish;

  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).

  programs.firefox.enable = true;
  programs.sway.enable = true;
  programs.fish.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      libx11
      sdl3
      stdenv.cc.cc.lib
      vulkan-loader
    ];
  };

  hardware.graphics.enable = true;
  hardware.bluetooth.enable = true;

  fonts.packages = with pkgs; [
    noto-fonts
    iosevka
  ];

  fonts.fontconfig = {
    enable = true;
    antialias = true;
    hinting.enable = true;
  };

  # keyd
  services.keyd = {
    enable = true;
    keyboards = {
      # The name is just the name of the configuration file, it does not really matter
      default = {
        ids = [ "*" ]; # what goes into the [id] section, here we select all keyboards
        # Everything but the ID section:
        settings = {
          # The main layer, if you choose to declare it in Nix
          main = {
            capslock = "overload(control, capslock)";
            #rightcontrol = "overload(meta, f23)";
            #leftcontrol = "overload(meta, f23)";

	          #leftalt = "leftcontrol";
	          #rightalt = "rightcontrol";

	          #compose = "rightalt";
	          #leftmeta = "leftalt";
          };
          otherlayer = {};
        };
      };
    };
  };

  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # minidlna
  #{
  #  services.minidlna.enable = false;
  #}

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  services.openssh.enable = true;
  services.openssh.settings.X11Forwarding = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ 4533 ];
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
