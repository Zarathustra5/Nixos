{ config, pkgs, ... }:

{
  # Поддержка встроенной графики Intel (Kaby Lake Refresh / UHD 620)
  hardware.graphics = {
    enable = true;
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
    ];
  };

  # Поддержка тачпада, трекпоинта и экрана Wacom
  services.libinput.enable = true;
  services.xserver.wacom.enable = true;

  # Акселерометр для трансформации в планшет
  hardware.sensor.iio.enable = true;
  environment.systemPackages = [ pkgs.iio-sensor-proxy ];

  # Энергосбережение ThinkPad
  services.tlp = {
    enable = true;
    settings = {
      CPU_SCALING_GOVERNOR_ON_AC = "performance";
      CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
      START_CHARGE_THRESH_BAT0 = 75; # Продлевает жизнь батарее
      STOP_CHARGE_THRESH_BAT0 = 80;
    };
  };

  hardware.enableRedistributableFirmware = true;
}
