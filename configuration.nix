{ config, pkgs, ... }:

{
  imports = [
    ./hardware-configuration.nix
    ./thinkpad-x1-yoga.nix
  ];

  # Загрузчик GRUB
  boot.loader.grub.enable = true;
  boot.loader.grub.device = "/dev/sda";
  boot.loader.grub.useOSProber = true;

  # Имя хоста и сеть
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # Часовой пояс
  time.timeZone = "Europe/Moscow";

  # Локализация
  i18n.defaultLocale = "ru_RU.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "ru_RU.UTF-8";
    LC_IDENTIFICATION = "ru_RU.UTF-8";
    LC_MEASUREMENT = "ru_RU.UTF-8";
    LC_MONETARY = "ru_RU.UTF-8";
    LC_NAME = "ru_RU.UTF-8";
    LC_NUMERIC = "ru_RU.UTF-8";
    LC_PAPER = "ru_RU.UTF-8";
    LC_TELEPHONE = "ru_RU.UTF-8";
    LC_TIME = "ru_RU.UTF-8";
  };

  # Настройка X11, раскладки и оконного менеджера i3
  services.xserver = {
    enable = true;
    displayManager.lightdm.enable = true;

    # Раскладка клавиатуры (переключение по Alt+Shift)
    xkb = {
      layout = "us,ru";
      options = "grp:alt_shift_toggle";
      variant = "";
    };

    windowManager.i3 = {
      enable = true;
      extraPackages = with pkgs; [
        rofi
        i3status
        i3lock
      ];
    };
  };

  services.displayManager.defaultSession = "none+i3";

  services.picom = {
    enable = true;
    backend = "xrender";           # Аппаратное ускорение через GPU Intel
    vSync = true;              # Убирает тиринг (полосы при видео/скроллинге)
    fade = true;               # Плавное появление/исчезновение окон
    fadeDelta = 4;
    shadow = true;             # Мягкие тени под окнами
    shadowOpacity = 0.6;
    settings = {
      use-damage = false;
      # Красивое размытие фона (Dual-Kawase Blur)
      blur = {
        method = "dual_kawase";
        strength = 5;
      };
      corner-radius = 8;        # Скругление углов окон (современный вид)
      rounded-corners-exclude = [
        "window_type = 'dock'"
        "class_g = 'Polybar'"
      ];
    };
  };

  # Звук (современный PipeWire)
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  services.openssh = {
    enable = true;
    openFirewall = true;
    settings = {
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = true;
      PermitRootLogin = "no";
    };
  };

  users.users."user" = {
    isNormalUser = true;
    description = "user";
    extraGroups = [ "networkmanager" "wheel" "video" "input" ];
  };

  # Разрешить проприетарные пакеты (драйверы и т.д.)
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # --- Сборка lite
    wget
    vim
    git
    kitty                    # Терминал по умолчанию под конфиг i3
    brightnessctl            # Регулировка яркости экрана
    pavucontrol              # Графический микшер звука
    networkmanagerapplet     # Иконка сети в трее (nm-applet)
    xss-lock                 # Блокировка экрана
    xrandr                   # Управление экранами (нужно для скрипта поворота)
    xf86_input_wacom         # Управление стилусом и тачем Yoga (xsetwacom)
    # --- Сборка standart
    #picom
    #fastfetch
    #htop
    #nix-output-monitor
    #dunst # notifications
    #lxappearance # customize i3 without config
    #bluez
    #playerctl
    #mesa
    #feh
    #polybar
    #killall
    #pcmanfm
    #mousepad
    #ncdu
    #udiskie
    #nsxiv
    #zathura
    #p7zip
    #xarchiver
    #galculator
    #cmatrix
    #xorg.xkill
    #autorandr
    # --- Сборка full
    #brave
    #flameshot
    #anydesk
    #easyeffects
    #kotatogram-desktop
    #materialgram
    #telegram-desktop
    #krita
    #okular
    #syncthing
    #keepassxc
    #obsidian
    #simplescreenrecorder
    #thunderbird
    #transmission_4
    #vscode
    #zed-editor
    #vlc
    #vmware-workstation
    #xournalpp
    #libreoffice
    #docker
  ];
# appimage - hiddify, tg-ws-proxy

  # Базовый моноширинный шрифт для i3 и терминала
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
  };
  nix.settings.auto-optimise-store = true;

  # Включение Flakes и современного CLI nix
  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.stateVersion = "26.05";
}
