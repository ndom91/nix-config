# Shared by the laptops, ndo-gb and ndo2
{
  powerManagement.enable = true;

  # make 3.5mm jack work
  boot.extraModprobeConfig = ''
    options snd_hda_intel model=headset-mode
  '';

  hardware = {
    acpilight.enable = true;
    cpu.intel.updateMicrocode = true;
  };

  services = {
    libinput.touchpad.tappingButtonMap = "lrm";
    logind.settings.Login.HandleLidSwitch = "suspend-then-hibernate";
    thermald.enable = true;

    pipewire.alsa = {
      enable = true;
      support32Bit = true;
    };

    tlp = {
      enable = true;
      settings = {
        CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
        STOP_CHARGE_THRESH_BAT0 = 95;
        TLP_DEFAULT_MODE = "BAT";
      };
    };
  };
}
